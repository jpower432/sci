// SPDX-License-Identifier: Apache-2.0

// Schema lifecycle: experimental | stable | deprecated
@gemara(status="stable")
package gemara

@go(gemara)

// EvaluationLog contains the results of evaluating a set of Layer 2 controls.
#EvaluationLog: {
	#Log
	metadata: type: "EvaluationLog"
	// result is the aggregate outcome across all evaluations in this log
	result: #Result
	evaluations: [#ControlEvaluation, ...#ControlEvaluation] @go(Evaluations,type=[]*ControlEvaluation)

	// selection is the selection applied to this run, once per log, when one was
	// applied. Requirements it left out are absent from the log, not Not
	// Applicable. source Configuration marks a selection made outside a Policy,
	// such as a tool's config; it has no justification behind it. Tools must set
	// this whenever they applied a selection; CUE cannot check that.
	selection?: #RunSelection @go(Selection,optional=nillable)

	// Within one evidence list an id appears once: listing an item twice in the
	// same place says nothing. Every rule here skips an item with no id, which
	// the schema already reports where the id is missing.
	for i, evaluation in evaluations
	for j, assessment in evaluation."assessment-logs"
	if assessment.evidence != _|_ {
		let positions = {
			for k, item in assessment.evidence
			if item.id != _|_ {
				(item.id): "\(k)": k
			}
		}
		for id, ks in positions
		if len(ks) > 1 {
			_evidenceIDRepeatedInList: "\(i).\(j)": (id): error("evidence id \(id) appears more than once in one evidence list")
		}
	}

	// Items are grouped by id, keyed by where each sits in the log, and each
	// occurrence is compared with the first occurrence of its id, so a log where
	// many assessments cite one item validates in linear time.

	// Across the log an evidence id names exactly one evidence item. The same
	// item may appear under its id in another assessment's evidence, which is how
	// one artifact supports several results; two different items may not share
	// an id.
	for id, occurrences in {
		for i, evaluation in evaluations
		for j, assessment in evaluation."assessment-logs"
		if assessment.evidence != _|_
		for k, item in assessment.evidence
		if item.id != _|_ {
			(item.id): "evaluations.\(i).assessment-logs.\(j).evidence.\(k)": item
		}
	} {
		if len(occurrences) > 1 {
			let at = [for o, _ in occurrences {o}]
			let items = [for o in occurrences {o}]
			for n, item in items
			if n > 0 {
				_evidenceIDReuse: "evidence id \(id) names two different evidence items in this log: \(at[n]) differs from \(at[0])": true & (item == items[0])
			}
		}
	}

	// The source check below and the reuse check above are assignments rather
	// than conditions. An assignment involving an incomplete item stays
	// incomplete and waits, while a condition fails on it and hides every other
	// error in the log.
	//
	// The declared ids are field names, so a mapping reference with no id leaves
	// them incomplete and the source checks wait until the id is supplied; the
	// missing id is reported where it is missing. They are read by iterating
	// metadata's fields, because selecting mapping-references directly fails as
	// a whole when any one entry is invalid, and every sourced item would then be
	// reported as undeclared.

	// The mapping-reference ids declared in this log's metadata, which an
	// evidence source's reference-id must name.
	_declaredReferenceIDs: {for k, refs in metadata if k == "mapping-references" for r in refs {(r.id): true}}

	// An evidence source names where the evidence came from, so its reference-id
	// must be a mapping reference declared in this log's metadata.
	for evaluation in evaluations
	for assessment in evaluation."assessment-logs"
	if assessment.evidence != _|_
	for item in assessment.evidence
	if item.id != _|_
	if item.source != _|_ {
		_evidenceSourceDeclared: "evidence \(item.id) names a source that is not declared in metadata.mapping-references": true & _declaredReferenceIDs[item.source."reference-id"]
	}

	// A selection's policy and catalogs are read from this log's metadata, so
	// each reference-id must be a mapping reference declared there.
	if selection != _|_ {
		// A selection from a Policy names that Policy.
		if selection.source == "Policy" {
			_selectionPolicyNamed: "a selection from a Policy must name the policy": true & (selection.policy != _|_)
		}

		// A selection from configuration has no Policy behind it, so it names none.
		if selection.source == "Configuration" {
			_configurationHasNoPolicy: "a selection from configuration names no policy": true & (selection.policy == _|_)
		}

		if selection.policy != _|_ {
			// A selection's policy is read from this log's metadata, so its
			// reference-id must be a mapping reference declared there.
			_selectionReferenceDeclared: "selection policy \(selection.policy."reference-id") is not declared in metadata.mapping-references": true & _declaredReferenceIDs[selection.policy."reference-id"]
		}
		for c in selection.catalogs {
			_selectionReferenceDeclared: "selection catalog \(c."reference-id") is not declared in metadata.mapping-references": true & _declaredReferenceIDs[c."reference-id"]
		}
	}
}

// RunSelection records the selection a run applied: where it came from and
// which applicability groups of which catalogs were in play.
#RunSelection: {
	// source says where the selection came from. Policy: a Policy decided it, and
	// policy names that Policy. Configuration: the run's own configuration
	// decided it, outside any Policy.
	source: #SelectionSource

	// policy is the Policy that made the selection. Required when source is
	// Policy and absent when it is Configuration; #EvaluationLog checks both.
	policy?: #ArtifactMapping @go(Policy,optional=nillable)

	// catalogs lists the catalogs the selection applied to, each with the
	// applicability groups that were in play.
	catalogs: [#RunSelectionCatalog, ...#RunSelectionCatalog] @go(Catalogs,type=[]RunSelectionCatalog)
}

// SelectionSource says who made a run's selection.
#SelectionSource: "Policy" | "Configuration" @go(-)

// RunSelectionCatalog is the selection applied to one catalog.
#RunSelectionCatalog: {
	// reference-id identifies the catalog, as a mapping reference declared in the log's metadata
	"reference-id": string @go(ReferenceId)

	// applicability lists the applicability groups of the catalog that were in play
	applicability: [string, ...string] @go(Applicability,type=[]string)
}

// ControlEvaluation contains the results of evaluating a single Layer 5 control.
#ControlEvaluation: {
	name:    string
	result:  #Result
	message: string
	control: #EntryMapping
	"assessment-logs": [#AssessmentLog, ...#AssessmentLog] @go(AssessmentLogs,type=[]*AssessmentLog)
	"assessment-logs": [...{
		// each assessment log's requirement.reference-id must match the control's reference-id, and is taken from the control when left out
		requirement: "reference-id": (control."reference-id")
	}]
	"assessment-logs": [#_AssessmentLogStrict, ...#_AssessmentLogStrict]
}

// _AssessmentLogStrict layers the "start required unless unexecuted" rule on top of #AssessmentLog
#_AssessmentLogStrict: {
	@go(-)
} & #AssessmentLog & {
	result: #Result
	if result != "Not Run" && result != "Unknown" && result != "Not Applicable" {
		start: #Datetime
	}
}

// AssessmentLog contains the results of executing a single assessment procedure for a control requirement.
// An assessment log MUST include start unless its result is Not Run, Unknown or Not Applicable.
#AssessmentLog: {
	// Requirement should map to the assessment requirement for this assessment.
	requirement: #EntryMapping
	// Plan maps to the policy assessment plan being executed.
	plan?: #EntryMapping @go(Plan,optional=nillable)
	// Description provides a summary of the assessment procedure.
	description: string
	// Result is the overall outcome of the assessment procedure, matching the result of the last step that was run.
	result: #Result
	// Message provides additional context about the assessment result.
	message: string
	// Applicability is the applicability groups the requirement belongs to, copied from the catalog so a consumer can apply its own Policy without fetching it; not the selection.
	applicability: [string, ...string] @go(Applicability,type=[]string)
	// Steps are sequential actions taken as part of the assessment, which may halt the assessment if a failure occurs.
	steps: [#AssessmentStep, ...#AssessmentStep]
	// Steps-executed is the number of steps that were executed as part of the assessment.
	SE="steps-executed"?: int & >=0 @go(StepsExecuted)
	// Start is the timestamp when the assessment began.
	// Assessments that never executed have no start time to record.
	start?: #Datetime

	// End is the timestamp when the assessment concluded.
	end?: #Datetime
	// Recommendation provides guidance on how to address a failed assessment.
	recommendation?: string
	// ConfidenceLevel indicates the evaluator's confidence level in this specific assessment result.
	"confidence-level"?: #ConfidenceLevel @go(ConfidenceLevel)
	// Evidence records the raw data cited to support this assessment's opinion.
	evidence?: [#Evidence, ...#Evidence] @go(Evidence,type=[]Evidence)
	evidence?: [#_EvidenceStrict, ...#_EvidenceStrict]

	// when steps-executed is set, it must not exceed the number of listed steps
	if SE != _|_ {
		_stepsExecutedWithinSteps: "steps-executed (\(SE)) must not exceed the number of listed steps (\(len(steps)))": true & (SE <= len(steps))
	}

	// Method maps to the method entry used to run this assessment.
	// Stand-in for gemaraproj/gemara#506; replace with its shape when it merges.
	method?: #EntryMapping @go(Method,optional=nillable)

	// Executor is the actor that ran this assessment.
	// Stand-in for gemaraproj/gemara#506; replace with its shape when it merges.
	executor?: #Actor @go(Executor,optional=nillable)

	// ParameterValues are the values the assessment ran with.
	// Stand-in for gemaraproj/gemara#506; replace with its shape when it merges.
	"parameter-values"?: [#ParameterValue, ...#ParameterValue] @go(ParameterValues,type=[]ParameterValue)
}

// ParameterValue is the value one parameter took in an assessment.
#ParameterValue: {
	// id names the parameter
	id: string
	// value is what the parameter was set to
	value: number | string
}

#AssessmentStep: string @go(-)

// Result is the outcome of an evaluation. Each outcome answers one question:
// does anyone claim the requirement does not apply?
#Result:
	// Not Run: the requirement applies and no evaluation was attempted: no check
	// exists, the run stopped, a manual step is pending, or someone skipped it on
	// purpose. The message should give the reason.
	"Not Run" |
	// Passed: the evaluation ran and the requirement is met.
	"Passed" |
	// Failed: the evaluation ran and the requirement is not met. Missing evidence
	// for what the requirement asks is Failed or Unknown, never Not Applicable.
	"Failed" |
	// Needs Review: the evaluation could not decide and another method or a
	// person can. This includes a precondition of the check, not of the
	// requirement, that the target lacks, such as a data file the requirement
	// does not ask for.
	"Needs Review" |
	// Not Applicable: the evaluator found during the run that a precondition of
	// the requirement is false: a condition in its text, such as a repository
	// with no releases. The message must name the precondition. It is a finding
	// made during one run, and it is not a failure. It is not an exclusion: in a
	// Statement of Applicability "not applicable" records an exclusion with a
	// justification, which is recorded in the Policy's requirements, not here.
	"Not Applicable" |
	// Unknown: an evaluation began and reached no verdict, for example because
	// the evaluator could not tell whether a precondition holds.
	"Unknown" @go(-)
