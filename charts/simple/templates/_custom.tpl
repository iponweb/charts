{{/*
Get image definition by the reference name
*/}}
{{- define "metachart.imageSpecByRef" -}}
{{- /* Cleanup context from the function params */}}
{{- $params := $.params | deepCopy }}
{{- $context := omit $ "params" }}
{{- /* Get params */}}
{{- $resource := $params.resource }}
{{- $image := index $.Values.images $params.imageRef -}}
{{- /* Execution */}}
{{- $result := dict
  "image" (printf "%s:%s" $image.repository $image.tag)
  "imagePullPolicy" $image.pullPolicy
}}
{{- /* Return */}}
{{- $result | toJson }}
{{- end }}

{{- define "metachart.checksum" -}}
{{- include "metachart.checksumKinds" (merge (dict "params"
    (dict
      "kinds" (list "configmaps" "secrets")
    )) $) }}
{{- end }}

{{/*
Narrow the effective context ($.Metachart.Context) by the `context` of a nested
definition (a job or a pod built inside of another resource), the definition
wins.

Params:

  definition : dict - Nested definition carrying the optional `context` key

Return: `Metachart` dict in json format
*/}}
{{- define "metachart.narrowContext" -}}
{{- /* Cleanup context from the function params */}}
{{- $params := $.params | deepCopy }}
{{- $context := omit $ "params" }}
{{- /* Get params */}}
{{- $definition := $params.definition }}
{{- /* Execution */}}
{{- $result := deepCopy (default dict $context.Metachart) }}
{{- /* Built with `set`, not `merge`: sprig merge treats false as empty */}}
{{- $_ := set $result "Context" (include "metachart.mergeConcatLists" (dict "params" (dict
  "source" (default dict $result.Context)
  "target" (default dict $definition.context)
)) | fromJson) }}
{{- /* Return */}}
{{- $result | toJson }}
{{- end }}

{{- define "metachart.affinity.pod.soft" -}}
{{- /* Cleanup context from the function params */}}
{{- $params := $.params | deepCopy }}
{{- $context := omit $ "params" }}
{{- /* Get params */}}
{{- $component := $params.component }}
{{- /* Execution */}}
{{- $result := dict
  "preferredDuringSchedulingIgnoredDuringExecution" (list
    (
      dict
        "podAffinityTerm" (dict
          "labelSelector" (dict
            "matchLabels" (include "metachart.selectorLabels" (merge (dict "params"
              (dict
                "component" $component
              )) $context) | fromJson
            )
          )
          "topologyKey" "kubernetes.io/hostname"
        )
        "weight" 1
    )
  )
}}
{{- /* Return */}}
{{- $result | toJson }}
{{- end }}

{{- define "metachart.affinity.pod.hard" -}}
{{- /* Cleanup context from the function params */}}
{{- $params := $.params | deepCopy }}
{{- $context := omit $ "params" }}
{{- /* Get params */}}
{{- $component := $params.component }}
{{- /* Execution */}}
{{- $result := dict
  "requiredDuringSchedulingIgnoredDuringExecution" (list
    (
      dict
        "labelSelector" (dict
          "matchLabels" (include "metachart.selectorLabels" (merge (dict "params"
            (dict
              "component" $component
            )) $context) | fromJson
          )
        )
        "topologyKey" "kubernetes.io/hostname"
    )
  )
}}
{{- /* Return */}}
{{- $result | toJson }}
{{- end }}

{{/*
Render all raw templates

Return: yaml
*/}}
{{- define "metachart.renderRawTemplates" }}
{{- /* Cleanup context from the function params */}}
{{- $params := default dict $.params | deepCopy }}
{{- $context := omit $ "params" }}
{{- /* Get params */}}
{{- /* Execution */}}
{{- $result := "" }}
{{- range $resourceName, $resourceTemplate := $.Values.rawTemplates }}
  {{- $result = printf "%s---\n%s\n...\n" $result (tpl $resourceTemplate $context) }}
{{- end }}
{{- /* Return */}}
{{- $result }}
{{- end }}
