// Command openapi writes the OpenAPI 3.1 document served by the API to disk
// as both YAML and JSON. The JSON file is the input for Dart client generation.
package main

import (
	"encoding/json"
	"flag"
	"fmt"
	"os"
	"path/filepath"

	"github.com/go-chi/chi/v5"

	"pos-platform/backend/internal/api"
)

func main() {
	yamlOut := flag.String("out", "../openapi/openapi.yaml", "file to write the OpenAPI YAML document to")
	jsonOut := flag.String("json-out", "../openapi/openapi.json", "file to write the OpenAPI JSON document to")
	flag.Parse()

	router := chi.NewMux()
	h := api.RegisterRoutes(router, api.Deps{})

	specYAML, err := h.OpenAPI().YAML()
	if err != nil {
		fail("marshal OpenAPI YAML", err)
	}
	specJSON, err := json.MarshalIndent(h.OpenAPI(), "", "  ")
	if err != nil {
		fail("marshal OpenAPI JSON", err)
	}
	specJSON = append(specJSON, '\n')

	writeFile(*yamlOut, specYAML)
	writeFile(*jsonOut, specJSON)
}

func writeFile(path string, data []byte) {
	if err := os.MkdirAll(filepath.Dir(path), 0o755); err != nil {
		fail("create output directory", err)
	}
	if err := os.WriteFile(path, data, 0o644); err != nil {
		fail("write "+path, err)
	}
	fmt.Printf("wrote %s (%d bytes)\n", path, len(data))
}

func fail(action string, err error) {
	fmt.Fprintf(os.Stderr, "%s: %v\n", action, err)
	os.Exit(1)
}
