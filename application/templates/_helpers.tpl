{{/* vim: set filetype=mustache: */}}

{{/*
Define the name of the chart/application.
*/}}
{{- define "application.name" -}}
{{- default .Chart.Name .Values.applicationName | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
Define the name of the chart/application.
*/}}
{{- define "application.version" -}}
  {{- $version := default "" .Values.deployment.image.tag -}}
  {{- regexReplaceAll "[^a-zA-Z0-9_\\.\\-]" $version "-" | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
Renders a value that contains template.
Usage:
{{ include "application.tplvalues.render" ( dict "value" .Values.path.to.the.Value "context" $) }}
*/}}
{{- define "application.tplvalues.render" -}}
    {{- if typeIs "string" .value }}
        {{- tpl .value .context }}
    {{- else }}
        {{- tpl (.value | toYaml) .context }}
    {{- end }}
{{- end -}}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "application.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "application.labels" -}}
helm.sh/chart: {{ include "application.chart" . }}
{{- with include "application.version" . }}
app.kubernetes.io/version: {{ quote . }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
app.kubernetes.io/part-of: {{ include "application.name" . }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "application.selectorLabels" -}}
app.kubernetes.io/name: {{ include "application.name" . }}
{{- end }}

{{/*
Allow the release namespace to be overridden
*/}}
{{- define "application.namespace" -}}
{{- default .Release.Namespace .Values.namespaceOverride -}}
{{- end -}}

{{/*
Name of the KongPlugin rendered for a kongPlugins.plugins entry: "<application name>-<key>".
Usage:
{{ include "application.kongPluginName" (dict "key" "ip-allowlist" "context" $) }}
*/}}
{{- define "application.kongPluginName" -}}
{{- printf "%s-%s" (include "application.name" .context) .key | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
Comma-separated names of the enabled kongPlugins entries, for the konghq.com/plugins
annotation. Empty unless kongPlugins.enabled and kongPlugins.attachToIngress.
*/}}
{{- define "application.kongPluginNames" -}}
{{- $names := list -}}
{{- if and (.Values.kongPlugins).enabled .Values.kongPlugins.attachToIngress -}}
{{- range $key, $plugin := .Values.kongPlugins.plugins -}}
{{- if $plugin -}}
{{- $names = append $names (include "application.kongPluginName" (dict "key" $key "context" $)) -}}
{{- end -}}
{{- end -}}
{{- end -}}
{{- join "," $names -}}
{{- end -}}
