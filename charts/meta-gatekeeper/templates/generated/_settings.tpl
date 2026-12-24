{{- /* Resources definition */}}
{{- define "metachart.settings" }}
assign:
  apiVersion: mutations.gatekeeper.sh/v1
  kindCamelCase: Assign
  preprocess: false
assignimage:
  apiVersion: mutations.gatekeeper.sh/v1alpha1
  kindCamelCase: AssignImage
  preprocess: false
assignmetadata:
  apiVersion: mutations.gatekeeper.sh/v1
  kindCamelCase: AssignMetadata
  preprocess: false
audittriggers:
  apiVersion: audit.gatekeeper.sh/v1alpha1
  kindCamelCase: AuditTrigger
  preprocess: false
configpodstatuses:
  apiVersion: status.gatekeeper.sh/v1beta1
  kindCamelCase: ConfigPodStatus
  preprocess: false
configs:
  apiVersion: config.gatekeeper.sh/v1alpha1
  kindCamelCase: Config
  preprocess: false
connectionpodstatuses:
  apiVersion: status.gatekeeper.sh/v1alpha1
  kindCamelCase: ConnectionPodStatus
  preprocess: false
connections:
  apiVersion: connection.gatekeeper.sh/v1beta1
  kindCamelCase: Connection
  preprocess: false
constraintpodstatuses:
  apiVersion: status.gatekeeper.sh/v1beta1
  kindCamelCase: ConstraintPodStatus
  preprocess: false
constrainttemplatepodstatuses:
  apiVersion: status.gatekeeper.sh/v1beta1
  kindCamelCase: ConstraintTemplatePodStatus
  preprocess: false
constrainttemplates:
  apiVersion: templates.gatekeeper.sh/v1
  kindCamelCase: ConstraintTemplate
  preprocess: false
expansiontemplate:
  apiVersion: expansion.gatekeeper.sh/v1beta1
  kindCamelCase: ExpansionTemplate
  preprocess: false
expansiontemplatepodstatuses:
  apiVersion: status.gatekeeper.sh/v1beta1
  kindCamelCase: ExpansionTemplatePodStatus
  preprocess: false
modifyset:
  apiVersion: mutations.gatekeeper.sh/v1
  kindCamelCase: ModifySet
  preprocess: false
mutatorpodstatuses:
  apiVersion: status.gatekeeper.sh/v1beta1
  kindCamelCase: MutatorPodStatus
  preprocess: false
providerpodstatuses:
  apiVersion: status.gatekeeper.sh/v1beta1
  kindCamelCase: ProviderPodStatus
  preprocess: false
providers:
  apiVersion: externaldata.gatekeeper.sh/v1beta1
  kindCamelCase: Provider
  preprocess: false
syncsets:
  apiVersion: syncset.gatekeeper.sh/v1alpha1
  kindCamelCase: SyncSet
  preprocess: false
{{- end }}

{{- /* Root keys merged from global.<key> by metachart.applyGlobal; settings is always merged */}}
{{- define "metachart.globalKeys" }}
[]
{{- end }}