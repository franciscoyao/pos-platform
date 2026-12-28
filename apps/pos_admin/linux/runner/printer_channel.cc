#include "printer_channel.h"

#include <fcntl.h>
#include <glob.h>
#include <poll.h>
#include <sys/socket.h>
#include <sys/wait.h>
#include <unistd.h>

#include <algorithm>
#include <cctype>
#include <cerrno>
#include <chrono>
#include <csignal>
#include <cstdint>
#include <cstring>
#include <map>
#include <set>
#include <string>
#include <system_error>
#include <thread>
#include <utility>
#include <vector>

#ifndef AF_BLUETOOTH
#define AF_BLUETOOTH 31
#endif
#ifndef BTPROTO_RFCOMM
#define BTPROTO_RFCOMM 3
#endif

namespace {

constexpr int kRfcommChannel = 1;
constexpr int kConnectTimeoutMs = 10000;
constexpr int kWriteTimeoutMs = 10000;
constexpr int kCupsTimeoutMs = 15000;
constexpr int kCommandTimeoutMs = 5000;

struct DeviceEntry {
  std::string name;
  std::string id;
  std::string detail;
};

struct ProcessResult {
  int exit_code = -1;
  bool timed_out = false;
  bool spawn_failed = false;
  std::string output;
};

struct ReplyData {
  FlMethodCall* call = nullptr;
  gchar* code = nullptr;
  gchar* message = nullptr;
  FlValue* value = nullptr;
};

struct SockaddrRc {
  sa_family_t rc_family;
  uint8_t rc_bdaddr[6];
  uint8_t rc_channel;
};

std::string Trim(const std::string& value) {
  size_t start = 0;
  while (start < value.size() &&
         (value[start] == ' ' || value[start] == '\t' ||
          value[start] == '\r' || value[start] == '\n')) {
    ++start;
  }
  size_t end = value.size();
  while (end > start &&
         (value[end - 1] == ' ' || value[end - 1] == '\t' ||
          value[end - 1] == '\r' || value[end - 1] == '\n')) {
    --end;
  }
  return value.substr(start, end - start);
}

std::string ToLower(std::string value) {
  for (auto& ch : value) {
    if (ch >= 'A' && ch <= 'Z') ch = static_cast<char>(ch - 'A' + 'a');
  }
  return value;
}

std::string NormalizeMac(std::string mac) {
  mac = Trim(mac);
  std::string out;
  out.reserve(17);
  for (char ch : mac) {
    if (ch == '-') ch = ':';
    out.push_back(static_cast<char>(toupper(static_cast<unsigned char>(ch))));
  }
  return out;
}

int HexValue(char ch) {
  if (ch >= '0' && ch <= '9') return ch - '0';
  if (ch >= 'A' && ch <= 'F') return ch - 'A' + 10;
  if (ch >= 'a' && ch <= 'f') return ch - 'a' + 10;
  return -1;
}

bool MacToBluezBytes(const std::string& mac, uint8_t out[6]) {
  if (mac.size() != 17) return false;
  uint8_t bytes[6];
  for (int i = 0; i < 6; ++i) {
    if (i > 0 && mac[i * 3 - 1] != ':') return false;
    int hi = HexValue(mac[i * 3]);
    int lo = HexValue(mac[i * 3 + 1]);
    if (hi < 0 || lo < 0) return false;
    bytes[i] = static_cast<uint8_t>((hi << 4) | lo);
  }
  for (int i = 0; i < 6; ++i) out[i] = bytes[5 - i];
  return true;
}

std::string ResolveExecutable(const char* absolute, const char* fallback) {
  if (absolute && access(absolute, X_OK) == 0) return absolute;
  return fallback;
}

std::string GenericErrorMessage(int err) {
  std::string detail = std::generic_category().message(err);
  if (detail.empty()) return "erro " + std::to_string(err);
  return detail + " (" + std::to_string(err) + ")";
}

int RemainingMs(std::chrono::steady_clock::time_point deadline) {
  auto remaining = std::chrono::duration_cast<std::chrono::milliseconds>(
      deadline - std::chrono::steady_clock::now());
  return static_cast<int>(remaining.count());
}

int PollFd(int fd, short events, int timeout_ms) {
  auto deadline =
      std::chrono::steady_clock::now() + std::chrono::milliseconds(timeout_ms);
  for (;;) {
    int remaining = RemainingMs(deadline);
    if (remaining < 0) remaining = 0;
    pollfd pfd{};
    pfd.fd = fd;
    pfd.events = events;
    int rc = poll(&pfd, 1, remaining);
    if (rc < 0 && errno == EINTR) continue;
    return rc;
  }
}

ProcessResult RunProcess(const std::string& executable,
                         const std::vector<std::string>& args,
                         const std::vector<uint8_t>* input,
                         int timeout_ms,
                         bool capture_stderr) {
  ProcessResult result;
  int input_pipe[2] = {-1, -1};
  int output_pipe[2] = {-1, -1};
  if (input != nullptr) {
    if (pipe(input_pipe) != 0) {
      result.spawn_failed = true;
      return result;
    }
  }
  if (pipe(output_pipe) != 0) {
    if (input_pipe[0] >= 0) close(input_pipe[0]);
    if (input_pipe[1] >= 0) close(input_pipe[1]);
    result.spawn_failed = true;
    return result;
  }
  pid_t pid = fork();
  if (pid < 0) {
    close(output_pipe[0]);
    close(output_pipe[1]);
    if (input_pipe[0] >= 0) close(input_pipe[0]);
    if (input_pipe[1] >= 0) close(input_pipe[1]);
    result.spawn_failed = true;
    return result;
  }
  if (pid == 0) {
    if (input != nullptr) {
      dup2(input_pipe[0], STDIN_FILENO);
      close(input_pipe[0]);
      close(input_pipe[1]);
    }
    dup2(output_pipe[1], capture_stderr ? STDERR_FILENO : STDOUT_FILENO);
    close(output_pipe[0]);
    close(output_pipe[1]);
    int devnull = open("/dev/null", O_WRONLY);
    if (devnull >= 0) {
      dup2(devnull, capture_stderr ? STDOUT_FILENO : STDERR_FILENO);
      close(devnull);
    }
    std::vector<char*> argv;
    argv.push_back(const_cast<char*>(executable.c_str()));
    for (const auto& arg : args) {
      argv.push_back(const_cast<char*>(arg.c_str()));
    }
    argv.push_back(nullptr);
    if (executable.find('/') != std::string::npos) {
      execv(executable.c_str(), argv.data());
    } else {
      execvp(executable.c_str(), argv.data());
    }
    _exit(127);
  }

  int input_fd = input_pipe[1];
  int output_fd = output_pipe[0];
  if (input_pipe[0] >= 0) close(input_pipe[0]);
  close(output_pipe[1]);
  if (input_fd >= 0) {
    fcntl(input_fd, F_SETFL, fcntl(input_fd, F_GETFL, 0) | O_NONBLOCK);
  }
  fcntl(output_fd, F_SETFL, fcntl(output_fd, F_GETFL, 0) | O_NONBLOCK);

  size_t input_offset = 0;
  bool child_exited = false;
  int status = 0;
  auto deadline =
      std::chrono::steady_clock::now() + std::chrono::milliseconds(timeout_ms);

  while (!child_exited || input_fd >= 0 || output_fd >= 0) {
    if (!child_exited) {
      pid_t waited = waitpid(pid, &status, WNOHANG);
      if (waited == pid) {
        child_exited = true;
      } else if (waited < 0 && errno != EINTR) {
        result.spawn_failed = true;
        child_exited = true;
      }
    }
    if (child_exited && input_fd >= 0) {
      close(input_fd);
      input_fd = -1;
    }
    if (child_exited && output_fd < 0) break;
    int remaining = RemainingMs(deadline);
    if (remaining <= 0) {
      result.timed_out = !child_exited;
      break;
    }
    pollfd fds[2];
    int nfds = 0;
    int input_idx = -1;
    int output_idx = -1;
    if (input_fd >= 0) {
      fds[nfds].fd = input_fd;
      fds[nfds].events = POLLOUT;
      fds[nfds].revents = 0;
      input_idx = nfds++;
    }
    if (output_fd >= 0) {
      fds[nfds].fd = output_fd;
      fds[nfds].events = POLLIN;
      fds[nfds].revents = 0;
      output_idx = nfds++;
    }
    int wait_ms = std::min(remaining, 200);
    int poll_result = poll(nfds > 0 ? fds : nullptr, nfds, wait_ms);
    if (poll_result < 0 && errno != EINTR) break;
    if (poll_result <= 0) continue;

    if (input_idx >= 0 &&
        (fds[input_idx].revents & (POLLOUT | POLLERR | POLLHUP))) {
      size_t remaining_bytes = input->size() - input_offset;
      if (remaining_bytes == 0) {
        close(input_fd);
        input_fd = -1;
      } else {
        size_t chunk = std::min<size_t>(remaining_bytes, 65536);
        ssize_t written =
            write(input_fd, input->data() + input_offset, chunk);
        if (written > 0) {
          input_offset += static_cast<size_t>(written);
        } else if (written < 0 && errno != EAGAIN && errno != EWOULDBLOCK &&
                   errno != EINTR) {
          close(input_fd);
          input_fd = -1;
        }
      }
    }
    if (output_idx >= 0 &&
        (fds[output_idx].revents & (POLLIN | POLLHUP | POLLERR))) {
      char buffer[4096];
      ssize_t read_bytes = read(output_fd, buffer, sizeof(buffer));
      if (read_bytes > 0) {
        result.output.append(buffer, static_cast<size_t>(read_bytes));
      } else if (read_bytes == 0) {
        close(output_fd);
        output_fd = -1;
      } else if (errno != EAGAIN && errno != EWOULDBLOCK && errno != EINTR) {
        close(output_fd);
        output_fd = -1;
      }
    }
  }

  if (input_fd >= 0) close(input_fd);
  if (result.timed_out && !child_exited) {
    kill(pid, SIGKILL);
    while (waitpid(pid, &status, 0) < 0 && errno == EINTR) {
    }
    child_exited = true;
  } else if (!child_exited) {
    while (waitpid(pid, &status, 0) < 0 && errno == EINTR) {
    }
    child_exited = true;
  }
  if (output_fd >= 0) {
    char buffer[4096];
    for (;;) {
      ssize_t read_bytes = read(output_fd, buffer, sizeof(buffer));
      if (read_bytes > 0) {
        result.output.append(buffer, static_cast<size_t>(read_bytes));
      } else if (read_bytes < 0 && errno == EINTR) {
        continue;
      } else {
        break;
      }
    }
    close(output_fd);
  }
  if (!result.timed_out && !result.spawn_failed) {
    if (WIFEXITED(status)) {
      result.exit_code = WEXITSTATUS(status);
    } else if (WIFSIGNALED(status)) {
      result.exit_code = 128 + WTERMSIG(status);
    }
  }
  return result;
}

std::vector<std::pair<std::string, std::string>> ListCupsDestinations() {
  std::vector<std::pair<std::string, std::string>> destinations;
  std::string lpstat = ResolveExecutable("/usr/bin/lpstat", "lpstat");
  ProcessResult result =
      RunProcess(lpstat, {"-v"}, nullptr, kCommandTimeoutMs, false);
  if (result.spawn_failed || result.timed_out) return destinations;
  const std::string prefix = "device for ";
  size_t start = 0;
  while (start < result.output.size()) {
    size_t end = result.output.find('\n', start);
    if (end == std::string::npos) end = result.output.size();
    std::string line = Trim(result.output.substr(start, end - start));
    start = end + 1;
    if (line.rfind(prefix, 0) != 0) continue;
    size_t colon = line.find(": ", prefix.size());
    if (colon == std::string::npos) continue;
    std::string queue =
        Trim(line.substr(prefix.size(), colon - prefix.size()));
    std::string uri = Trim(line.substr(colon + 2));
    if (!queue.empty() && !uri.empty()) {
      destinations.emplace_back(queue, uri);
    }
  }
  return destinations;
}

std::vector<DeviceEntry> ParseBluetoothctlOutput(const std::string& output) {
  std::vector<DeviceEntry> entries;
  size_t start = 0;
  while (start < output.size()) {
    size_t end = output.find('\n', start);
    if (end == std::string::npos) end = output.size();
    std::string line = Trim(output.substr(start, end - start));
    start = end + 1;
    if (line.rfind("Device ", 0) != 0) continue;
    std::string rest = Trim(line.substr(7));
    size_t space = rest.find(' ');
    std::string mac = NormalizeMac(space == std::string::npos
                                       ? rest
                                       : rest.substr(0, space));
    std::string name =
        space == std::string::npos ? std::string() : Trim(rest.substr(space + 1));
    uint8_t bytes[6];
    if (!MacToBluezBytes(mac, bytes)) continue;
    if (name.empty()) name = mac;
    entries.push_back({name, mac, "Bluetooth (BlueZ)"});
  }
  return entries;
}

void SortAndDedupeEntries(std::vector<DeviceEntry>* entries) {
  std::sort(entries->begin(), entries->end(),
            [](const DeviceEntry& a, const DeviceEntry& b) {
              std::string left = ToLower(a.name);
              std::string right = ToLower(b.name);
              if (left != right) return left < right;
              return a.id < b.id;
            });
  std::set<std::string> seen;
  std::vector<DeviceEntry> unique;
  unique.reserve(entries->size());
  for (auto& entry : *entries) {
    if (seen.insert(entry.id).second) unique.push_back(std::move(entry));
  }
  *entries = std::move(unique);
}

std::vector<DeviceEntry> ListBluetoothEntries() {
  std::vector<DeviceEntry> entries;
  for (const auto& destination : ListCupsDestinations()) {
    if (destination.second.rfind("bluetooth://", 0) != 0) continue;
    entries.push_back(
        {destination.first, "cups:" + destination.first, "Fila CUPS (Bluetooth)"});
  }
  std::string bluetoothctl =
      ResolveExecutable("/usr/bin/bluetoothctl", "bluetoothctl");
  ProcessResult result = RunProcess(bluetoothctl, {"devices", "Paired"},
                                    nullptr, kCommandTimeoutMs, false);
  std::vector<DeviceEntry> bluez =
      ParseBluetoothctlOutput(result.output);
  if (bluez.empty()) {
    result = RunProcess(bluetoothctl, {"paired-devices"}, nullptr,
                        kCommandTimeoutMs, false);
    bluez = ParseBluetoothctlOutput(result.output);
  }
  for (auto& entry : bluez) entries.push_back(std::move(entry));
  SortAndDedupeEntries(&entries);
  return entries;
}

std::vector<DeviceEntry> ListUsbEntries() {
  std::vector<DeviceEntry> entries;
  glob_t matches{};
  if (glob("/dev/usb/lp*", 0, nullptr, &matches) == 0) {
    for (size_t i = 0; i < matches.gl_pathc; ++i) {
      std::string path = matches.gl_pathv[i];
      size_t slash = path.find_last_of('/');
      std::string base =
          slash == std::string::npos ? path : path.substr(slash + 1);
      entries.push_back(
          {"Impressora USB (" + base + ")", path, path + " · ligação direta"});
    }
    globfree(&matches);
  }
  for (const auto& destination : ListCupsDestinations()) {
    const std::string& uri = destination.second;
    if (uri.rfind("usb://", 0) != 0 && uri.rfind("ippusb://", 0) != 0 &&
        uri.rfind("parallel://", 0) != 0) {
      continue;
    }
    entries.push_back(
        {destination.first, "cups:" + destination.first, "Fila CUPS (USB)"});
  }
  SortAndDedupeEntries(&entries);
  return entries;
}

void SetErrnoError(int err, std::string* code, std::string* message) {
  if (err == EACCES || err == EPERM) {
    *code = "PERMISSION";
  } else if (err == ENOENT || err == ENODEV || err == ENXIO) {
    *code = "NOT_FOUND";
  } else if (err == ETIMEDOUT) {
    *code = "TIMEOUT";
  } else {
    *code = "PRINT_FAILED";
  }
  *message = GenericErrorMessage(err);
}

void SetBluetoothErrnoError(int err, std::string* code, std::string* message) {
  if (err == EAFNOSUPPORT || err == EPROTONOSUPPORT || err == ESOCKTNOSUPPORT ||
      err == ENOSYS) {
    *code = "UNSUPPORTED_BLUETOOTH";
    *message = "Bluetooth não está disponível neste sistema.";
    return;
  }
  if (err == EACCES || err == EPERM) {
    *code = "PERMISSION";
  } else if (err == ENODEV || err == ENOENT || err == ECONNREFUSED ||
             err == EHOSTDOWN || err == EHOSTUNREACH || err == ENETUNREACH) {
    *code = "NOT_FOUND";
  } else if (err == ETIMEDOUT) {
    *code = "TIMEOUT";
  } else {
    *code = "PRINT_FAILED";
  }
  *message = GenericErrorMessage(err);
}

bool WriteAllWithTimeout(int fd,
                         const uint8_t* data,
                         size_t size,
                         int timeout_ms,
                         int* error_code) {
  auto deadline =
      std::chrono::steady_clock::now() + std::chrono::milliseconds(timeout_ms);
  size_t offset = 0;
  while (offset < size) {
    int remaining = RemainingMs(deadline);
    if (remaining <= 0) {
      *error_code = ETIMEDOUT;
      return false;
    }
    size_t chunk = std::min<size_t>(size - offset, 65536);
    ssize_t written = write(fd, data + offset, chunk);
    if (written > 0) {
      offset += static_cast<size_t>(written);
      continue;
    }
    if (written < 0 && errno == EINTR) continue;
    if (written < 0 && (errno == EAGAIN || errno == EWOULDBLOCK)) {
      int poll_result = PollFd(fd, POLLOUT, remaining);
      if (poll_result == 0) {
        *error_code = ETIMEDOUT;
        return false;
      }
      if (poll_result < 0) {
        *error_code = errno;
        return false;
      }
      continue;
    }
    *error_code = written == 0 ? EIO : errno;
    return false;
  }
  return true;
}

bool PrintViaCups(const std::string& queue,
                  const std::vector<uint8_t>& bytes,
                  std::string* code,
                  std::string* message) {
  if (queue.empty() || queue.find('\n') != std::string::npos) {
    *code = "NOT_FOUND";
    *message = "Fila CUPS inválida.";
    return false;
  }
  std::string lp = ResolveExecutable("/usr/bin/lp", "lp");
  ProcessResult result =
      RunProcess(lp, {"-o", "raw", "-d", queue}, &bytes, kCupsTimeoutMs, true);
  if (result.spawn_failed) {
    *code = "PRINT_FAILED";
    *message = "Não foi possível executar o comando lp.";
    return false;
  }
  if (result.timed_out) {
    *code = "TIMEOUT";
    *message = "Tempo esgotado ao enviar para a fila CUPS.";
    return false;
  }
  if (result.exit_code == 0) return true;
  std::string detail = Trim(result.output);
  std::string lower = ToLower(detail);
  if (lower.find("no such file") != std::string::npos ||
      lower.find("no such printer") != std::string::npos ||
      lower.find("not found") != std::string::npos ||
      lower.find("unknown printer") != std::string::npos ||
      lower.find("no destination") != std::string::npos) {
    *code = "NOT_FOUND";
  } else if (lower.find("permission") != std::string::npos ||
             lower.find("access denied") != std::string::npos ||
             lower.find("forbidden") != std::string::npos ||
             lower.find("not authorized") != std::string::npos) {
    *code = "PERMISSION";
  } else if (lower.find("timeout") != std::string::npos ||
             lower.find("timed out") != std::string::npos) {
    *code = "TIMEOUT";
  } else {
    *code = "PRINT_FAILED";
  }
  if (detail.empty()) {
    detail = "lp terminou com código " + std::to_string(result.exit_code);
  }
  *message = detail;
  return false;
}

bool PrintDirectUsb(const std::string& device,
                    const std::vector<uint8_t>& bytes,
                    std::string* code,
                    std::string* message) {
  if (device.rfind("/dev/usb/lp", 0) != 0) {
    *code = "NOT_FOUND";
    *message = "Dispositivo USB inválido.";
    return false;
  }
  int fd = open(device.c_str(), O_WRONLY | O_NOCTTY | O_CLOEXEC);
  if (fd < 0) {
    SetErrnoError(errno, code, message);
    return false;
  }
  int error_code = 0;
  bool written =
      WriteAllWithTimeout(fd, bytes.data(), bytes.size(), kWriteTimeoutMs,
                          &error_code);
  close(fd);
  if (!written) {
    SetErrnoError(error_code, code, message);
    return false;
  }
  return true;
}

bool PrintUsb(const std::string& device,
              const std::vector<uint8_t>& bytes,
              std::string* code,
              std::string* message) {
  if (device.rfind("cups:", 0) == 0) {
    return PrintViaCups(device.substr(5), bytes, code, message);
  }
  return PrintDirectUsb(device, bytes, code, message);
}

bool ConnectRfcomm(const std::string& mac,
                   int* out_socket,
                   std::string* code,
                   std::string* message) {
  uint8_t bytes[6];
  if (!MacToBluezBytes(mac, bytes)) {
    *code = "NOT_FOUND";
    *message = "Endereço Bluetooth inválido.";
    return false;
  }
  int fd = socket(AF_BLUETOOTH, SOCK_STREAM | SOCK_CLOEXEC, BTPROTO_RFCOMM);
  if (fd < 0) {
    SetBluetoothErrnoError(errno, code, message);
    return false;
  }
  SockaddrRc address{};
  address.rc_family = AF_BLUETOOTH;
  std::memcpy(address.rc_bdaddr, bytes, 6);
  address.rc_channel = static_cast<uint8_t>(kRfcommChannel);
  int flags = fcntl(fd, F_GETFL, 0);
  fcntl(fd, F_SETFL, flags | O_NONBLOCK);
  int rc = connect(fd, reinterpret_cast<sockaddr*>(&address), sizeof(address));
  if (rc < 0 && errno != EINPROGRESS) {
    int error_code = errno;
    close(fd);
    SetBluetoothErrnoError(error_code, code, message);
    return false;
  }
  if (rc < 0) {
    int poll_result = PollFd(fd, POLLOUT, kConnectTimeoutMs);
    if (poll_result == 0) {
      close(fd);
      *code = "TIMEOUT";
      *message = "Tempo esgotado ao ligar à impressora Bluetooth.";
      return false;
    }
    if (poll_result < 0) {
      int error_code = errno;
      close(fd);
      SetBluetoothErrnoError(error_code, code, message);
      return false;
    }
    int socket_error = 0;
    socklen_t length = sizeof(socket_error);
    if (getsockopt(fd, SOL_SOCKET, SO_ERROR, &socket_error, &length) != 0) {
      socket_error = errno;
    }
    if (socket_error != 0) {
      close(fd);
      SetBluetoothErrnoError(socket_error, code, message);
      return false;
    }
  }
  *out_socket = fd;
  return true;
}

bool PrintBluetooth(const std::string& target,
                    const std::vector<uint8_t>& bytes,
                    std::string* code,
                    std::string* message) {
  if (target.rfind("cups:", 0) == 0) {
    return PrintViaCups(target.substr(5), bytes, code, message);
  }
  std::string mac = NormalizeMac(target);
  int fd = -1;
  if (!ConnectRfcomm(mac, &fd, code, message)) return false;
  int error_code = 0;
  bool written =
      WriteAllWithTimeout(fd, bytes.data(), bytes.size(), kWriteTimeoutMs,
                          &error_code);
  if (written) usleep(200000);
  close(fd);
  if (!written) {
    if (error_code == ETIMEDOUT) {
      *code = "TIMEOUT";
      *message = "Tempo esgotado ao enviar para a impressora Bluetooth.";
    } else if (error_code == EPIPE || error_code == ECONNRESET ||
               error_code == ENOTCONN) {
      *code = "PRINT_FAILED";
      *message = "A ligação Bluetooth caiu durante a impressão.";
    } else if (error_code == EACCES || error_code == EPERM) {
      *code = "PERMISSION";
      *message = GenericErrorMessage(error_code);
    } else {
      SetBluetoothErrnoError(error_code, code, message);
    }
    return false;
  }
  return true;
}

FlValue* DevicesToValue(const std::vector<DeviceEntry>& entries) {
  FlValue* list = fl_value_new_list();
  for (const auto& entry : entries) {
    FlValue* map = fl_value_new_map();
    fl_value_set_string_take(map, "name",
                             fl_value_new_string(entry.name.c_str()));
    fl_value_set_string_take(map, "address",
                             fl_value_new_string(entry.id.c_str()));
    fl_value_set_string_take(map, "device_name",
                             fl_value_new_string(entry.id.c_str()));
    fl_value_set_string_take(map, "detail",
                             fl_value_new_string(entry.detail.c_str()));
    fl_value_append_take(list, map);
  }
  return list;
}

gboolean ReplyOnMainThread(gpointer data) {
  ReplyData* reply = static_cast<ReplyData*>(data);
  if (!reply) return G_SOURCE_REMOVE;
  g_autoptr(GError) error = nullptr;
  if (reply->code == nullptr) {
    if (!fl_method_call_respond_success(reply->call, reply->value, &error)) {
      g_warning("Failed to respond to printer call: %s",
                error ? error->message : "unknown error");
    }
  } else {
    if (!fl_method_call_respond_error(reply->call, reply->code, reply->message,
                                      nullptr, &error)) {
      g_warning("Failed to respond with printer error: %s",
                error ? error->message : "unknown error");
    }
  }
  g_clear_object(&reply->call);
  if (reply->value) fl_value_unref(reply->value);
  g_free(reply->code);
  g_free(reply->message);
  delete reply;
  return G_SOURCE_REMOVE;
}

void PostReply(FlMethodCall* call,
               bool ok,
               const std::string& code,
               const std::string& message,
               FlValue* value) {
  ReplyData* reply = new ReplyData();
  reply->call = call;
  if (!ok) {
    reply->code = g_strdup(code.c_str());
    reply->message = g_strdup(message.c_str());
    if (value) fl_value_unref(value);
    reply->value = nullptr;
  } else {
    reply->code = nullptr;
    reply->message = nullptr;
    reply->value = value;
  }
  if (!g_idle_add(ReplyOnMainThread, reply)) {
    if (reply->call) g_object_unref(reply->call);
    if (reply->value) fl_value_unref(reply->value);
    g_free(reply->code);
    g_free(reply->message);
    delete reply;
  }
}

std::string GetStringArgument(FlValue* args, const char* key) {
  if (!args || fl_value_get_type(args) != FL_VALUE_TYPE_MAP) return std::string();
  FlValue* value = fl_value_lookup_string(args, key);
  if (!value || fl_value_get_type(value) != FL_VALUE_TYPE_STRING) {
    return std::string();
  }
  const gchar* text = fl_value_get_string(value);
  return text ? std::string(text) : std::string();
}

std::vector<uint8_t> GetBytesArgument(FlValue* args, const char* key) {
  if (!args || fl_value_get_type(args) != FL_VALUE_TYPE_MAP) {
    return std::vector<uint8_t>();
  }
  FlValue* value = fl_value_lookup_string(args, key);
  if (!value || fl_value_get_type(value) != FL_VALUE_TYPE_UINT8_LIST) {
    return std::vector<uint8_t>();
  }
  size_t length = fl_value_get_length(value);
  const uint8_t* data = fl_value_get_uint8_list(value);
  if (!data || length == 0) return std::vector<uint8_t>();
  return std::vector<uint8_t>(data, data + length);
}

}  // namespace

PrinterChannel::PrinterChannel(FlBinaryMessenger* messenger) {
  std::signal(SIGPIPE, SIG_IGN);
  g_autoptr(FlStandardMethodCodec) codec = fl_standard_method_codec_new();
  channel_ = fl_method_channel_new(messenger, "pos_staff/printer",
                                   FL_METHOD_CODEC(codec));
  fl_method_channel_set_method_call_handler(channel_, HandleMethodCall, nullptr,
                                            nullptr);
}

PrinterChannel::~PrinterChannel() {
  if (channel_) {
    fl_method_channel_set_method_call_handler(channel_, nullptr, nullptr,
                                              nullptr);
    g_clear_object(&channel_);
  }
}

void PrinterChannel::HandleMethodCall(FlMethodChannel* channel,
                                      FlMethodCall* method_call,
                                      gpointer user_data) {
  (void)channel;
  (void)user_data;
  const std::string method = fl_method_call_get_name(method_call);
  FlValue* args = fl_method_call_get_args(method_call);
  if (method == "listBluetoothDevices" || method == "listUsbDevices") {
    g_object_ref(method_call);
    try {
      std::thread([method, method_call]() {
        std::vector<DeviceEntry> entries;
        if (method == "listBluetoothDevices") {
          entries = ListBluetoothEntries();
        } else {
          entries = ListUsbEntries();
        }
        PostReply(method_call, true, std::string(), std::string(),
                  DevicesToValue(entries));
      }).detach();
    } catch (...) {
      g_autoptr(GError) error = nullptr;
      fl_method_call_respond_error(method_call, "ERROR",
                                   "Não foi possível listar dispositivos.",
                                   nullptr, &error);
      g_object_unref(method_call);
    }
    return;
  }
  if (method == "printBluetooth" || method == "printUsb") {
    std::string target = method == "printBluetooth"
                             ? GetStringArgument(args, "address")
                             : GetStringArgument(args, "device_name");
    std::vector<uint8_t> bytes = GetBytesArgument(args, "data");
    if (target.empty() || bytes.empty()) {
      g_autoptr(GError) error = nullptr;
      fl_method_call_respond_error(
          method_call, "ARGUMENT",
          method == "printBluetooth" ? "address and data are required"
                                     : "device_name and data are required",
          nullptr, &error);
      return;
    }
    g_object_ref(method_call);
    try {
      std::thread([method, method_call, target = std::move(target),
                   bytes = std::move(bytes)]() mutable {
        std::string code;
        std::string message;
        bool ok = method == "printBluetooth"
                      ? PrintBluetooth(target, bytes, &code, &message)
                      : PrintUsb(target, bytes, &code, &message);
        if (!ok && code.empty()) {
          code = "PRINT_FAILED";
          message = "Falha ao imprimir.";
        }
        PostReply(method_call, ok, code, message, nullptr);
      }).detach();
    } catch (...) {
      g_autoptr(GError) error = nullptr;
      fl_method_call_respond_error(method_call, "PRINT_FAILED",
                                   "Não foi possível iniciar a impressão.",
                                   nullptr, &error);
      g_object_unref(method_call);
    }
    return;
  }
  g_autoptr(GError) error = nullptr;
  fl_method_call_respond_not_implemented(method_call, &error);
}
