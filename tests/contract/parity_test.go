package contracts_test

import (
	"bytes"
	"encoding/json"
	"errors"
	"net/url"
	"os"
	"path/filepath"
	"strings"
	"testing"

	"github.com/oasdiff/yaml"
	"github.com/santhosh-tekuri/jsonschema/v6"
)

const (
	fixtureManifest = "contracts/fixtures/v1/cases.json"
	computeExamples = "contracts/python-compute/v1/fixtures/examples.json"
	installation    = "contracts/site-installation/v1/schema.json"
	publicAPI       = "api/openapi.yaml"
)

type contractCase struct {
	Name      string                     `json:"name"`
	Schema    string                     `json:"schema"`
	Valid     *bool                      `json:"valid"`
	Payload   string                     `json:"payload"`
	Example   []string                   `json:"example"`
	Overrides map[string]json.RawMessage `json:"overrides"`
}

type contractFixtures struct {
	Cases    []contractCase             `json:"cases"`
	Payloads map[string]json.RawMessage `json:"payloads"`
}

func TestContractFixtureParity(t *testing.T) {
	root, err := filepath.Abs("../..")
	if err != nil {
		t.Fatal(err)
	}
	var fixtures contractFixtures
	if err := json.Unmarshal(readFixture(t, filepath.Join(root, fixtureManifest)), &fixtures); err != nil {
		t.Fatalf("decode shared fixture manifest: %v", err)
	}
	if len(fixtures.Cases) == 0 {
		t.Fatal("shared fixture manifest contains no cases")
	}
	var examples map[string]map[string]json.RawMessage
	if err := json.Unmarshal(readFixture(t, filepath.Join(root, computeExamples)), &examples); err != nil {
		t.Fatalf("decode private compute examples: %v", err)
	}

	compiler := localContractCompiler(t, root)
	names := make(map[string]bool, len(fixtures.Cases))
	for _, fixture := range fixtures.Cases {
		if fixture.Name == "" || names[fixture.Name] {
			t.Fatalf("missing or duplicate fixture name %q", fixture.Name)
		}
		names[fixture.Name] = true

		t.Run(fixture.Name, func(t *testing.T) {
			if fixture.Valid == nil || fixture.Schema == "" {
				t.Fatal("each fixture needs a schema and an explicit validity expectation")
			}
			path, fragment, _ := strings.Cut(fixture.Schema, "#")
			location := schemaLocation(filepath.Join(root, filepath.FromSlash(path)), fragment)
			schema, err := compiler.Compile(location)
			if err != nil {
				t.Fatalf("compile %s: %v", fixture.Schema, err)
			}
			instance := fixtureInstance(t, fixture, fixtures.Payloads, examples)
			err = schema.Validate(instance)
			if err != nil {
				var rejection *jsonschema.ValidationError
				if !errors.As(err, &rejection) {
					t.Fatalf("unexpected validator failure: %v", err)
				}
			}
			if (err == nil) != *fixture.Valid {
				t.Fatalf("schema %s: expected validity %t, validation error: %v", fixture.Schema, *fixture.Valid, err)
			}
		})
	}
}

// Register files as well as their declared schema IDs. OpenAPI refers to the
// installation file by path and the private compute contracts use its ID.
func localContractCompiler(t *testing.T, root string) *jsonschema.Compiler {
	t.Helper()
	compiler := jsonschema.NewCompiler()
	compiler.DefaultDraft(jsonschema.Draft2020)
	compiler.AssertFormat()
	compiler.UseLoader(jsonschema.SchemeURLLoader{})

	schemas, err := filepath.Glob(filepath.Join(root, "contracts/python-compute/v1/*.schema.json"))
	if err != nil {
		t.Fatal(err)
	}
	schemas = append(schemas, filepath.Join(root, installation), filepath.Join(root, publicAPI))
	for _, path := range schemas {
		raw := readFixture(t, path)
		if filepath.Ext(path) == ".yaml" {
			converted, err := yaml.YAMLToJSON(raw)
			if err != nil {
				t.Fatalf("convert %s to JSON: %v", path, err)
			}
			raw = converted
		}
		document, ok := decodeInstance(t, raw).(map[string]any)
		if !ok {
			t.Fatalf("schema document %s must be an object", path)
		}
		if err := compiler.AddResource(schemaLocation(path, ""), document); err != nil {
			t.Fatalf("register %s: %v", path, err)
		}
		if id, ok := document["$id"].(string); ok {
			if err := compiler.AddResource(id, document); err != nil {
				t.Fatalf("register %s: %v", id, err)
			}
		}
	}
	return compiler
}

func schemaLocation(path, fragment string) string {
	location := url.URL{Scheme: "file", Path: filepath.ToSlash(path), Fragment: fragment}
	return location.String()
}

// Each case starts from a separate decode. Overrides replace complete members
// of that object so a rejection cannot change a reused example.
func fixtureInstance(
	t *testing.T,
	fixture contractCase,
	payloads map[string]json.RawMessage,
	examples map[string]map[string]json.RawMessage,
) any {
	t.Helper()
	var raw json.RawMessage
	switch {
	case fixture.Payload != "" && len(fixture.Example) == 0:
		raw = payloads[fixture.Payload]
	case fixture.Payload == "" && len(fixture.Example) == 2:
		raw = examples[fixture.Example[0]][fixture.Example[1]]
	default:
		t.Fatal("select one named payload or one private compute example")
	}
	if raw == nil {
		t.Fatal("fixture payload or example is missing")
	}
	instance := decodeInstance(t, raw)
	if len(fixture.Overrides) == 0 {
		return instance
	}
	object, ok := instance.(map[string]any)
	if !ok {
		t.Fatal("overrides require a JSON object")
	}
	for name, value := range fixture.Overrides {
		object[name] = decodeInstance(t, value)
	}
	return object
}

func readFixture(t *testing.T, path string) []byte {
	t.Helper()
	raw, err := os.ReadFile(path)
	if err != nil {
		t.Fatal(err)
	}
	return raw
}

func decodeInstance(t *testing.T, raw []byte) any {
	t.Helper()
	// Preserve number tokens so validation does not depend on float64 rounding.
	instance, err := jsonschema.UnmarshalJSON(bytes.NewReader(raw))
	if err != nil {
		t.Fatalf("decode JSON for schema validation: %v", err)
	}
	return instance
}
