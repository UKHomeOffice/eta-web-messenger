{{/*
Selector labels. app.kubernetes.io/name is fixed so selectors stay stable across releases.
*/}}
{{- define "ukvi-eta.selectorLabels" -}}
app.kubernetes.io/name: ukvi-eta
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Standard labels plus user-provided commonLabels, excluding keys owned by the selector.
*/}}
{{- define "ukvi-eta.labels" -}}
{{ include "ukvi-eta.selectorLabels" . }}
helm.sh/chart: {{ printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- range $k := keys .Values.commonLabels | sortAlpha }}
{{- if and (ne $k "app.kubernetes.io/name") (ne $k "app.kubernetes.io/instance") }}
{{ $k }}: {{ index $.Values.commonLabels $k | quote }}
{{- end }}
{{- end }}
{{- end }}

{{- define "ukvi-eta.name" -}}
{{- required "app.name is required" .Values.app.name -}}
{{- end }}

{{/*
Proxy server-block config: optional extra directives, then the logging API location.
As on ACP, this location sits outside the proxy's default location, so NAXSI does not inspect it.
*/}}
{{- define "ukvi-eta.proxyServerConfig" -}}
{{- with .Values.nginx.serverConfig }}{{ . | trim }}

{{ end -}}
location {{ required "runtimeConfig.logEndpoint is required" .Values.runtimeConfig.logEndpoint }} {
    proxy_pass http://127.0.0.1:{{ .Values.containerPorts.loggingApi }};
    proxy_http_version 1.1;
    proxy_set_header Host $host;
    proxy_set_header X-Real-IP $remote_addr;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    proxy_set_header X-Forwarded-Proto $scheme;
}
{{- end }}

{{- define "ukvi-eta.namespace" -}}
{{- required "global.namespace is required" .Values.global.namespace -}}
{{- end }}
