{{- define "app.name" -}}
{{- .Chart.Name }}
{{- end }}

{{- define "app.dbEnv" -}}
- name: PRODUCT_DB_SSLMODE
  value: require
- name: PRODUCT_DB_HOST
  valueFrom:
    secretKeyRef:
      name: product-db
      key: host
- name: PRODUCT_DB_READ_HOST
  valueFrom:
    secretKeyRef:
      name: product-db
      key: reader
- name: PRODUCT_DB_PORT
  valueFrom:
    secretKeyRef:
      name: product-db
      key: port
- name: PRODUCT_DB_USER
  valueFrom:
    secretKeyRef:
      name: product-db
      key: username
- name: PRODUCT_DB_PASSWORD
  valueFrom:
    secretKeyRef:
      name: product-db
      key: password
- name: PRODUCT_DB_NAME
  valueFrom:
    secretKeyRef:
      name: product-db
      key: dbname
{{- end }}
