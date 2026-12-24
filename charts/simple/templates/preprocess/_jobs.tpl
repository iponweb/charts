{{- define "metachart.preprocess.jobs" -}}
{{- /* Cleanup context from the function params */}}
{{- $params := $.params | deepCopy }}
{{- $context := omit $ "params" }}
{{- /* Get params */}}
{{- $definition := $params.definition }}
{{- $name := $params.name }}
{{- $component := $params.component }}
{{- /* Execution */}}
{{- /* The job `context` is a layer of $.Metachart.Context, never rendered. A
       standalone resource has it stripped and merged by metachart.buildResource */}}
{{- if hasKey $definition "context" }}
  {{- $metachart := include "metachart.narrowContext" (set (omit $context "params") "params" (dict "definition" $definition)) | fromJson }}
  {{- $context = set (omit $context "Metachart") "Metachart" $metachart }}
  {{- $definition = omit $definition "context" }}
{{- end }}
{{- /* Read pod definition */}}
{{- $pod := $definition.spec.pod | deepCopy }}
{{- $_ := unset $definition.spec "pod" }}
{{- /* Apply metadata */}}
{{- $_ = set $pod "metadata" (include "metachart.resourceMeta" (merge (dict "params"
  (dict
    "definition" $pod
    "name" $name
    "component" $component
    "withName" false
  )) $context) | fromJson) }}
{{- /* Apply pod defaults */}}
{{- $pod = include "metachart.setDefaults" (merge (dict "params"
  (dict
    "definition" $pod
    "kind" "pods"
  )) $context) | fromJson }}
{{- /* Set spec.template */}}
{{- $_ = set $definition.spec "template" (
  include "metachart.preprocess.pods" (merge (dict "params"
    (dict
      "definition" $pod
      "name" $name
      "component" $component
    )) $context) | fromJson)
}}
{{- /* Return */}}
{{- $definition | toJson }}
{{- end }}
