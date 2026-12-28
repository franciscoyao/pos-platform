package api

import "testing"

func TestValidatePrinterFieldsAllConnections(t *testing.T) {
	tests := []struct {
		name      string
		connType  string
		ip        string
		port      int
		devAddr   string
		devName   string
		station   string
		paper     int
		wantError bool
	}{
		{name: "lan valid", connType: "lan", ip: "192.168.1.50", port: 9100, station: "kitchen", paper: 80},
		{name: "wifi valid", connType: "wifi", ip: "192.168.1.60", port: 9100, station: "bar", paper: 58},
		{name: "wifi hostname valid", connType: "wifi", ip: "printer-bar.local", port: 9100, station: "bar", paper: 80},
		{name: "wifi missing ip", connType: "wifi", ip: "", port: 9100, station: "bar", paper: 80, wantError: true},
		{name: "bluetooth valid", connType: "bluetooth", devAddr: "AA:BB:CC:DD:EE:FF", devName: "TM-P20", port: 9100, station: "cashier", paper: 58},
		{name: "bluetooth missing addr", connType: "bluetooth", devName: "TM-P20", port: 9100, station: "cashier", paper: 80, wantError: true},
		{name: "usb valid", connType: "usb", devName: "/dev/usb/lp0", port: 9100, station: "kitchen", paper: 80},
		{name: "usb missing device", connType: "usb", port: 9100, station: "kitchen", paper: 80, wantError: true},
		{name: "invalid connection type", connType: "serial", ip: "192.168.1.10", port: 9100, station: "kitchen", paper: 80, wantError: true},
		{name: "invalid station", connType: "lan", ip: "192.168.1.10", port: 9100, station: "office", paper: 80, wantError: true},
		{name: "invalid paper width", connType: "lan", ip: "192.168.1.10", port: 9100, station: "kitchen", paper: 72, wantError: true},
	}
	for _, tc := range tests {
		t.Run(tc.name, func(t *testing.T) {
			err := validatePrinterFields("Impressora", tc.connType, tc.ip, tc.port, tc.devAddr, tc.devName, tc.station, tc.paper)
			if tc.wantError && err == nil {
				t.Fatalf("expected error for %s, got nil", tc.name)
			}
			if !tc.wantError && err != nil {
				t.Fatalf("unexpected error for %s: %v", tc.name, err)
			}
		})
	}
}
