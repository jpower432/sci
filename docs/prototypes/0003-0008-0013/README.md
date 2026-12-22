# Prototype: proposals 0003, 0008 and 0013

This branch is a reference prototype for three draft proposals. It is not meant to be merged.

- 0003, assets, risk assessment and residual risk: gemaraproj/enhancements#15
- 0008, applicability: gemaraproj/enhancements#12
- 0013, verifications, findings and opinion in the AuditLog: no pull request yet

It builds their Design Details in the gemara CUE schema and makes them consistent with each other.

## What it implements

- **Risk register.** The `RiskCatalog` is the risk register for a scope. It holds asset classes,
  classifications and the assets in scope, and gives each risk an inherent rating (impact,
  likelihood, severity) with no control counted.
- **Treatments in the register.** Each risk's treatment is decided in the register: `mitigated`,
  `accepted` (with authority, justification, criteria and review), `shared` or `avoided`.
- **Policy scope assets.** Scope is a list of assets, each naming a register asset class,
  selecting real `resources` and carrying the `applicability` groups that bind it. `scope.out`
  holds exclusions with a `reason`.
- **Policy requirements.** `requirements.guidance` (obligations with a `binding`) and
  `requirements.controls`. A control's justification names what it `implements` or `mitigates`.
- **Target residuals.** A Policy states one residual per register treatment it cites, with
  `accepted-by` (a role the Policy declares) and `accepted` (a date).
- **`accepts` on exclusions.** An excluded control names the register acceptance it relies on in
  `accepts`; `mitigates` names mitigations only.
- **AuditLog.** Findings, verifications and observations per proposal 0013, with an actual residual
  per audited target, recorded beside the Policy's `target-residual` it is compared with.

## Files

Schema files changed: `auditlog.cue`, `controlcatalog.cue`, `entities.cue`, `evaluationlog.cue`,
`guidancecatalog.cue`, `mapping_inline.cue`, `mappingdocument.cue`, `metadata.cue`, `policy.cue`,
`riskcatalog.cue` and `vectorcatalog.cue`.

- `examples/tlp-storage/`: one storage service from register to audit, walked through in
  [tutorial.md](tutorial.md).
- `test/test-data/`: good and bad fixtures, each with a row in `fixtures.yaml`.
  `good-proposal-0003-*.yaml` are the 0003 examples copied verbatim. `good-stress-*.yaml` are the
  stress-test scenarios.
- `cmd/internal/cmd/testdata/openapi.golden.yaml` and the Go tests under `cmd/` follow the schema
  changes. No generated Go was edited by hand.
- This folder: this README and the working notes below.

## Validate

From the repository root:

```sh
make cuefmtcheck lintcue test
make genopenapi genjsonschema
cue vet -d '#Policy' . examples/tlp-storage/storage-policy-tlp-red.yaml
```

Use the definition that matches the file, such as `#RiskCatalog` or `#AuditLog`.

## Tool rules, not CUE

CUE checks rules within one file. Anything that needs a second file is left to tools. Examples:
resolving the selection, whether a cited treatment exists and has the right kind, which controls
carry a mitigation, a residual against its category's `max-severity`, resource matching, a
residual's acceptor against the risk's accountable owner, the scope's high-water mark, and audit
coverage per governed target. [fit-and-strain.md](fit-and-strain.md) lists each under "Rules the
schema cannot carry" (R ids), and [tutorial.md](tutorial.md) ends with a summary.

## Working notes

The other files are working notes from the prototype rounds. Earlier text in them is history and
keeps the names of its round.

- [tutorial.md](tutorial.md): the storage example, step by step.
- [fit-and-strain.md](fit-and-strain.md): where the drafts fit, strain and contradict.
- [stress-test.md](stress-test.md): scenarios that push the model, and cases from the #636
  discussion.
- [soa-delta.md](soa-delta.md): what changed in each round.
- [proposal-changes.md](proposal-changes.md): what each proposal must change to match.

Ids used in the notes:

| Prefix | Meaning |
|---|---|
| F | A fit between drafts (fit-and-strain.md) |
| S | A strain (fit-and-strain.md) |
| C | A contradiction (fit-and-strain.md); in proposal-changes.md, C1 and C2 are field-name review decisions |
| R | A rule the schema cannot carry, left to tools (fit-and-strain.md) |
| W | A round 2 design decision |
| X | A round 3 design decision |
| N | A field-name review decision |
| D | A 0003 review decision (D1 accepted residuals, D2 inherent ratings, D3 the categorization mapping, since dropped, D4 context-only `extends`) |
| J | A case from the #636 discussion (stress-test.md) |
| Numbers 1–12 | Stress-test scenarios |

References to 0003 use the merged proposal's use cases, section names and open-question numbers.
