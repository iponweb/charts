{{- /* Resources definition */}}
{{- define "metachart.settings" }}
alertmanagerconfigs:
  apiVersion: monitoring.coreos.com/v1beta1
  kindCamelCase: AlertmanagerConfig
  preprocess: false
alertmanagers:
  apiVersion: monitoring.coreos.com/v1
  kindCamelCase: Alertmanager
  preprocess: false
podmonitors:
  apiVersion: monitoring.coreos.com/v1
  kindCamelCase: PodMonitor
  preprocess: false
probes:
  apiVersion: monitoring.coreos.com/v1
  kindCamelCase: Probe
  preprocess: false
prometheusagents:
  apiVersion: monitoring.coreos.com/v1alpha1
  kindCamelCase: PrometheusAgent
  preprocess: false
prometheuses:
  apiVersion: monitoring.coreos.com/v1
  kindCamelCase: Prometheus
  preprocess: false
prometheusrules:
  apiVersion: monitoring.coreos.com/v1
  kindCamelCase: PrometheusRule
  preprocess: false
scrapeconfigs:
  apiVersion: monitoring.coreos.com/v1alpha1
  kindCamelCase: ScrapeConfig
  preprocess: false
servicemonitors:
  apiVersion: monitoring.coreos.com/v1
  kindCamelCase: ServiceMonitor
  preprocess: false
thanosrulers:
  apiVersion: monitoring.coreos.com/v1
  kindCamelCase: ThanosRuler
  preprocess: false
{{- end }}

{{- /* Root keys merged from global.<key> by metachart.applyGlobal; settings is always merged */}}
{{- define "metachart.globalKeys" }}
[]
{{- end }}