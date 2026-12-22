// SPDX-License-Identifier: Apache-2.0

// Schema lifecycle: experimental | stable | deprecated
@gemara(status="stable")

package gemara

// Fields constrained by #URL and #Digest (evidence.cue) pin their Go projection to string. A named
// Go type here buys no validation — Go has no constructor to enforce the pattern —
// and would cost every consumer a conversion at every use site. The constraint is
// the value of the definition; the Go name is not.

// URL is a URI with a scheme. Any scheme is accepted (e.g. https, file, oci, s3,
// arn), so content hosted outside http(s) can be addressed.
#URL: =~"^[a-zA-Z][a-zA-Z0-9+.-]*:[^\\s]+$" @go(-)

// MappingReference is a reusable back-matter entry describing an external source or
// authority. It provides source identity and may provide a location, but does not
// itself represent a retrieved representation.
#MappingReference: {
	// id identifies this mapping reference within the artifact and, when url
	// is absent, the referenced artifact's metadata.id.
	id: string

	// title describes the purpose of this mapping reference at a glance
	title: string

	// version is the version identifier of the artifact being mapped to
	version: string

	// description is prose regarding the artifact's purpose or content
	description?: string

	// url is an optional location from which a representation of the referenced source
	// may be retrieved; preferably responds with Gemara-compatible YAML/JSON.
	// Any URI scheme is accepted (e.g. https, file, oci, s3, arn) so evidence can be
	// addressed wherever it actually lives. It is the named #URL type, like
	// entities' uri, so the pattern cannot drift.
	url?: #URL @go(Url,type=string)
}

// ArtifactMapping represents a mapping to an external artifact or artifact entry
#ArtifactMapping: {
	// reference-id identifies an element from a MappingReference in the artifact's metadata
	"reference-id": string @go(ReferenceId)

	// remarks is prose regarding the mapped artifact or the mapping relationship
	remarks?: string
}

// EntryReference names one entry in the artifact a #MultiEntryMapping refers to.
// Exactly one of entry-id and reference-id must be set; reference-id is deprecated.
#EntryReference: {
	// entry-id names one entry in the referenced artifact
	"entry-id"?: string @go(EntryId)

	// reference-id is deprecated for v1 and removed in v2; use entry-id.
	"reference-id"?: string @go(ReferenceId)

	// remarks is prose regarding the mapped entry or the mapping relationship
	remarks?: string
}

// MultiEntryMapping represents a mapping to an external reference with one or more entries.
// reference-id names an entry in this artifact's mapping-references; each item in
// entries names one entry of that artifact.
#MultiEntryMapping: {
	// top-level reference to the MappingReference entry
	#ArtifactMapping

	// entries lists the entries of the referenced artifact
	entries!: [#EntryReference, ...#EntryReference] @go(Entries)

	// each entry sets exactly one of entry-id and reference-id
	_entryIdentifiedOnce: {for i, e in entries {
		// len(entries) is only comparable once the list is concrete data; the bare
		// schema's open placeholder element is skipped.
		if len(entries) > 0 {
			"\(i)": len([for k, _ in e if k == "entry-id" || k == "reference-id" {1}]) & 1
		}
	}}
}

// EntryMapping represents how a specific entry maps to a MappingReference.
#EntryMapping: {
	// reference-id is the id for a MappingReference entry in the artifact's metadata
	"reference-id": string @go(ReferenceId)

	// entry-id is the identifier being mapped to in the referenced artifact
	"entry-id": string @go(EntryId)

	// remarks is prose describing the mapping relationship
	remarks?: string
}
