{{- define "metachart.preprocess.pods" -}}
{{- /* Cleanup context from the function params */}}
{{- $params := $.params | deepCopy }}{{- $context := omit $ "params" }}
{{- /* Get params */}}
{{- $definition := $params.definition }}
{{- $name := $params.name }}
{{- $component := $params.component }}
{{- /* The pod `context` is a layer of $.Metachart.Context, never rendered. A
       standalone resource has it stripped and merged by metachart.buildResource */}}
{{- if hasKey $definition "context" }}
  {{- $metachart := include "metachart.narrowContext" (set (omit $context "params") "params" (dict "definition" $definition)) | fromJson }}
  {{- $context = set (omit $context "Metachart") "Metachart" $metachart }}
  {{- $definition = omit $definition "context" }}
{{- end }}
{{- /* Drop volumes disabled through `enabled` */}}
{{- if hasKey $definition.spec "volumes" }}
  {{- $_ := set $definition.spec "volumes" (include "metachart.filterEnabled" (set (omit $context "params") "params" (dict
        "items" $definition.spec.volumes
        "name" (printf "%s.spec.volumes" $component))) | fromJsonArray) }}
{{- end }}
{{- /* Set pod.spec.initContainers*/}}
{{- if $definition.spec.initContainers }}
  {{- $initContainers := list }}
  {{- range $containerName, $container := $definition.spec.initContainers }}
    {{- if eq (include "metachart.enabled" (set (omit $context "params") "params" (dict
          "definition" $container
          "name" (printf "%s.spec.initContainers.%s" $component $containerName)))) "true" }}
      {{- $initContainers = append $initContainers (merge
        (dict "name" $containerName)
        (include "metachart.preprocess.containers" (merge (dict "params" (dict
          "definition" $container
          "name" (printf "%s.spec.initContainers.%s" $component $containerName)
        )) $context) | fromJson)
      ) }}
    {{- end }}
  {{- end }}
  {{- $_ := set $definition.spec "initContainers" $initContainers }}
{{- end }}
{{- /* Set pod.spec.containers*/}}
{{- if $definition.spec.containers }}
  {{- $containers := list }}
  {{- range $containerName, $container := $definition.spec.containers }}
    {{- if eq (include "metachart.enabled" (set (omit $context "params") "params" (dict
          "definition" $container
          "name" (printf "%s.spec.containers.%s" $component $containerName)))) "true" }}
      {{- $containers = append $containers (merge
          (dict "name" $containerName)
          (include "metachart.preprocess.containers" (merge (dict "params" (dict
            "definition" $container
            "name" (printf "%s.spec.containers.%s" $component $containerName)
          )) $context) | fromJson)
        ) }}
    {{- end }}
  {{- end }}
  {{- $_ := set $definition.spec "containers" $containers }}
{{- end }}
{{- $podAffinityPreset := "" }}
{{- if $definition.spec.podAffinityPreset }}
  {{- $podAffinityPreset = $definition.spec.podAffinityPreset }}
  {{- $_ := unset $definition.spec "podAffinityPreset" }}
{{- end }}
{{- $podAntiAffinityPreset := "" }}
{{- if $definition.spec.podAntiAffinityPreset }}
  {{- $podAntiAffinityPreset = $definition.spec.podAntiAffinityPreset }}
  {{- $_ := unset $definition.spec "podAntiAffinityPreset" }}
{{- end }}
{{- if not $definition.spec.affinity }}
  {{- if eq $podAffinityPreset "soft" }}
    {{- if not (hasKey $definition.spec "affinity") }}{{- $_ := set $definition.spec "affinity" dict }}{{- end }}
    {{- $_ := set $definition.spec.affinity "podAffinity" (include "metachart.affinity.pod.soft" (merge (dict "params" (dict
            "component" $component
          )) $context) | fromJson)}}
  {{- else if eq $podAffinityPreset "hard" }}
    {{- if not (hasKey $definition.spec "affinity") }}{{- $_ := set $definition.spec "affinity" dict }}{{- end }}
    {{- $_ := set $definition.spec.affinity "podAffinity" (include "metachart.affinity.pod.hard" (merge (dict "params" (dict
            "component" $component
          )) $context) | fromJson)}}
  {{- end }}
  {{- if eq $podAntiAffinityPreset "soft" }}
    {{- if not (hasKey $definition.spec "affinity") }}{{- $_ := set $definition.spec "affinity" dict }}{{- end }}
    {{- $_ := set $definition.spec.affinity "podAntiAffinity" (include "metachart.affinity.pod.soft" (merge (dict "params" (dict
            "component" $component
          )) $context) | fromJson)}}
  {{- else if eq $podAntiAffinityPreset "hard" }}
    {{- if not (hasKey $definition.spec "affinity") }}{{- $_ := set $definition.spec "affinity" dict }}{{- end }}
    {{- $_ := set $definition.spec.affinity "podAntiAffinity" (include "metachart.affinity.pod.hard" (merge (dict "params" (dict
            "component" $component
          )) $context) | fromJson)}}
  {{- end }}
{{- end }}
{{- /* Return */}}
{{- $definition | toJson }}
{{- end }}
