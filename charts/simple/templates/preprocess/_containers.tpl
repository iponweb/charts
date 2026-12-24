{{- define "metachart.preprocess.containers" -}}
{{- /* Cleanup context from the function params */}}
{{- $params := $.params | deepCopy }}{{- $context := omit $ "params" }}
{{- /* Building the Container resource */}}
{{- $definition := $params.definition }}
{{- $name := default "container" $params.name }}
{{- /* Execution */}}
{{- /* Apply container defaults */}}
{{- $definition = include "metachart.setDefaults" (merge (dict "params"
  (dict
    "definition" $definition
    "kind" "containers"
  )) $) | fromJson }}
{{- /* Container context: the resource context ($.Metachart.Context, itself the
       release context merged with the kind defaults and the resource) merged
       with settings.containers.defaults.context (applied above) and the
       container's own `context`, the upper layer wins. It becomes
       $.Metachart.Context for the `enabled` of the items below and is never
       rendered into the container */}}
{{- $containerContext := include "metachart.mergeConcatLists" (dict "params" (dict
  "source" (default dict (dig "Metachart" "Context" dict $context))
  "target" (default dict $definition.context)
)) | fromJson }}
{{- $definition = omit $definition "context" }}
{{- /* Built with `set`, not `merge`: sprig merge treats false as empty and
       would overwrite it with the value of the resource layer */}}
{{- $metachart := deepCopy (default dict $context.Metachart) }}
{{- $_ := set $metachart "Context" $containerContext }}
{{- $_ = set $metachart "Container" (dict "name" (last (splitList "." $name))) }}
{{- $context = set (omit $context "Metachart") "Metachart" $metachart }}
{{- /* Drop list items disabled through `enabled` */}}
{{- range $key := list "env" "envFrom" "volumeMounts" }}
  {{- if hasKey $definition $key }}
    {{- $_ := set $definition $key (include "metachart.filterEnabled" (set (omit $context "params") "params" (dict
          "items" (get $definition $key)
          "name" (printf "%s.%s" $name $key))) | fromJsonArray) }}
  {{- end }}
{{- end }}
{{- /* Rendering */}}
{{- $result := merge
  (include "metachart.imageSpecByRef" (merge (dict "params" (dict "imageRef" $definition.imageRef)) $) | fromYaml)
  (omit $definition "imageRef" "enabled")
}}
{{- /* Return */}}
{{- $result | toJson }}
{{- end }}
