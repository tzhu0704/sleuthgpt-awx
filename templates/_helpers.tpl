{{- define "awx-cn.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{- define "awx-cn.operatorName" -}}
{{ include "awx-cn.name" . }}-operator-controller-manager
{{- end -}}

{{- define "awx-cn.managerRoleName" -}}
{{ include "awx-cn.name" . }}-operator-awx-manager-role
{{- end -}}

{{- define "awx-cn.leaderRoleName" -}}
{{ include "awx-cn.name" . }}-operator-leader-election-role
{{- end -}}

{{- define "awx-cn.labels" -}}
app.kubernetes.io/name: {{ include "awx-cn.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
helm.sh/chart: {{ .Chart.Name }}-{{ .Chart.Version | replace "+" "_" }}
{{- end -}}
