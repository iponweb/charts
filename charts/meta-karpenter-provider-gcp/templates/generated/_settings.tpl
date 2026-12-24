{{- /* Resources definition */}}
{{- define "metachart.settings" }}
gcecustommachinetypes:
  apiVersion: karpenter.k8s.gcp/v1alpha1
  kindCamelCase: GCECustomMachineType
  preprocess: false
gcenodeclasses:
  apiVersion: karpenter.k8s.gcp/v1alpha1
  kindCamelCase: GCENodeClass
  preprocess: false
nodeclaims:
  apiVersion: karpenter.sh/v1
  kindCamelCase: NodeClaim
  preprocess: false
nodeoverlays:
  apiVersion: karpenter.sh/v1alpha1
  kindCamelCase: NodeOverlay
  preprocess: false
nodepools:
  apiVersion: karpenter.sh/v1
  kindCamelCase: NodePool
  preprocess: false
{{- end }}

{{- /* Root keys merged from global.<key> by metachart.applyGlobal; settings is always merged */}}
{{- define "metachart.globalKeys" }}
[]
{{- end }}