# Site installation contract v1

The approved Draft 2020-12 schema has the identifier
`https://gridmind.local/schemas/site-installation-config-v1.0.json`. Documents
declare `schema_version` as the string `"1.0"`. The public OpenAPI contract
uses this schema for installation documents and adds a draft-specific
restriction on server-owned metadata. [JSON Schema](schema.json) · [Public API](../../../docs/api/README.md)

This release retains the exact schema bytes verified by the T00 manifest.
The blank template can carry explicit nulls for unknown inputs. The Abuja
profile is an approved synthetic seed with its own provenance. Each site
supplies its own asset ratings, load groups, tariff schedules, simulation
inputs and operating policy. [T00 manifest](../../../docs/validation/T01_FIXTURE_MANIFEST.json)

## Validation boundary

The schema checks shape, supported codes and individual ranges. Real power
uses kW and energy uses kWh. Device nameplate fields preserve their own units
and bases. Rates use the currency, unit and effective dates from their
schedule. Go assesses cross-field consistency, provenance and readiness
before an installation version can be activated. Configuration shape and
activation checks support distinct stages of the draft workflow.

For draft writes, start with the blank template or an explicitly selected
source. Go owns version identifiers, status, readiness, validation summaries
and digests. A running simulation pins the immutable configuration and its
source profile. Review and activation changes are recorded on the version
record so historical runs retain the same inputs. [Project plan, installation lifecycle](../../../projectplan.md#23126-configuration-lifecycle-versioning-and-runtime-binding)

## Canonical JSON and SHA-256

The T00 digest establishes the JSON representation for version 1. The
reference tooling in `scripts/validate_configs.py` takes a decoded JSON
object and produces the following bytes.

1. Decode UTF-8 as a JSON object. Reject repeated member names after JSON
   string escapes have been resolved. The checks convert the approved YAML
   fixtures with the pinned PyYAML loader before serialising them.
2. Sort names in each object in Unicode code point order. Preserve array
   order and string code points. An explicit null stays in the object,
   while an omitted member contributes no bytes.
3. Encode integer tokens as exact decimal integers. A fraction or exponent
   token uses its IEEE 754 binary64 value. Use the shortest round-tripping
   decimal that the Python reference writes, retaining the floating-point
   kind. In fixed notation that includes `1.0` and `-0.0`. Use fixed
   notation for decimal exponents from -4 through 15. Outside that range,
   use lowercase `e` with a signed exponent of at least two digits.
   Reject non-finite values.
4. Write compact UTF-8 with unpadded comma and colon separators. Use the short
   JSON escapes for quotation marks, backslashes, backspace, form feed, line
   feed, carriage return and tab. Use lowercase four-digit Unicode escapes
   for other control characters in U+0000 through U+001F. Write the other
   Unicode scalars literally, including forward slashes. Reject unpaired
   surrogates. The first and last bytes are the object's braces.
5. Hash those bytes with SHA-256 and render the digest as 64 lowercase
   hexadecimal characters.

The approved seed digest covers the complete decoded seed. Runtime
configuration hashes will cover the immutable snapshot assembled by Go in
T04.5. When reproducing a digest, preserve the hashed object's scalar kinds
and use the canonical encoder. PostgreSQL `jsonb` text rendering can change
object formatting and numeric spellings. [Approved Abuja fingerprint](../../../docs/validation/T00_abuja_profile_validation_v1.1.md)

## Fixtures and verification

The fixture index contains the expected byte length and digest for each
approved YAML input. It also contains small JSON input strings, exact
canonical strings and digests for checking the same bytes from other
languages. Rejection fixtures cover ambiguous and unrepresentable inputs.
The manifest stores JSON strings as escaped text. Decode each string and
use its UTF-8 bytes for comparisons. [Serialisation fixtures](fixtures/canonical-json.json)

From the repository root, run `make contracts-check` after
`make bootstrap`. The check verifies both approved documents, the pinned
schema and seed fingerprints, the exact canonical bytes, and the rejection
cases. Go and Python also run the shared installation schema and public
draft cases. Go runtime snapshot hashing follows in T04.5.
[Shared fixture guide](../../fixtures/v1/README.md)
