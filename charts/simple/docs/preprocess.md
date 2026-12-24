# Preprocess

Some resources are using a bit different schema from the real one, so this
document describes that differences.

Also, it describes some optimization done to simplify chart usage.

## Image

That's not a resource, but it's a helper to store all images definitions
used in the release in one place.

Example:

```yaml
images:
  nginx:
    repository: nginx
    tag: latest
    pullPolicy: Always
```

## Conditional items

The `enabled` field is available not only for resources, but also for:

- `spec.containers` and `spec.initContainers` of a [Pod](#Pod)
- items of `spec.volumes` of a [Pod](#Pod)
- items of `env`, `envFrom` and `volumeMounts` of a [Container](#Container)

The value is a boolean or a string. A string is rendered as a template and must
produce `true` or `false`, otherwise the render fails. Items without the field
are enabled. Disabled items are dropped, the field itself is never rendered.

It works for `settings.<kind>.defaults` too, so an item can be declared once for
all containers or pods and switched by a single value.

Example:

```yaml
context:
  tls:
    enabled: false

settings:
  pods:
    defaults:
      spec:
        volumes:
          - name: tls
            enabled: '{{ $.Values.context.tls.enabled }}'
            secret:
              secretName: tls
        #: Required by the schema
        containers: {}

  containers:
    defaults:
      #: Required by the schema
      imageRef: nginx
      env:
        - name: TLS_CERT
          enabled: '{{ $.Values.context.tls.enabled }}'
          value: /etc/tls/tls.crt
      volumeMounts:
        - name: tls
          enabled: '{{ $.Values.context.tls.enabled }}'
          mountPath: /etc/tls
```

### Nested context

Jobs of a [CronJob](#CronJob), pods and containers accept the optional `context`
field with facts of their own. `enabled` of nested items reads them through
`$.Metachart.Context`, which is merged from the following layers, the last one
wins:

1. `context` of the release
2. `settings.<kind>.defaults.context`, where the kind is the one of the resource
   itself, for example `deployments`
3. `context` of the resource
4. `settings.jobs.defaults.context`, then `context` of the job (`spec.job`)
5. `settings.pods.defaults.context`, then `context` of the pod (`spec.pod`)
6. `settings.containers.defaults.context`, then `context` of the container

The field is never rendered. `enabled` of containers and `spec.volumes` items
sees the layers up to the pod, `enabled` of `env`, `envFrom` and `volumeMounts`
items sees all of them. All other template strings get the context of the
resource.

Example, a sidecar which does not get the variables shared by all containers:

```yaml
images:
  nginx:
    repository: nginx
    tag: latest
    pullPolicy: Always

settings:
  containers:
    defaults:
      #: Required by the schema
      imageRef: nginx
      context:
        database: true
      envFrom:
        - enabled: '{{ $.Metachart.Context.database }}'
          secretRef:
            name: database

pods:
  main:
    spec:
      containers:
        main:
          imageRef: nginx
        sidecar:
          imageRef: nginx
          context:
            database: false
```

## Container

That's not a independent resource but a part of the [Pod](#Pod) resource.

The `image` and `imagePullPolicy` replaced by the `imageRef` field which value
is a name of a [Image](#Image) object.

Items of `env`, `envFrom` and `volumeMounts` accept the optional `enabled`
field, see [Conditional items](#conditional-items).

## Pod

Fields `spec.containers` and `spec.initContainers` are maps instead of lists
which keys and values are [Container](#Container) names definition.

Containers, init containers and items of `spec.volumes` accept the optional
`enabled` field, see [Conditional items](#conditional-items).

Example:

```yaml
images:
  nginx:
    repository: nginx
    tag: latest
    pullPolicy: Always

pods:
  main:
    spec:
      containers:
        main:
          imageRef: nginx
```

will be rendered to:

```yaml
apiVersion: v1
kind: Pod
metadata:
  annotations: {}
  labels:
    app.kubernetes.io/component: pods-main
    app.kubernetes.io/instance: release-name
    app.kubernetes.io/managed-by: Helm
    app.kubernetes.io/version: none
    helm.sh/chart: simple-0.0.1
  name: release-name-main
spec:
  containers:
  - image: nginx:latest
    imagePullPolicy: Always
    name: main
```

### Affinity presets

Fields `podAffinityPreset` and `podAntiAffinityPreset` accept `soft` or `hard`
and generate affinity to the pods of the same resource by the
`kubernetes.io/hostname` topology key, similar to the Bitnami charts, see
[_affinities.tpl](https://github.com/bitnami/charts/blob/main/bitnami/common/templates/_affinities.tpl).
They are ignored if the standard `affinity` field is set.

## Deployment

1. Field `spec.template` is replaced by the `spec.pod` consuming [Pod](#Pod)
   resource
2. Field `spec.selector` enforced to discover only Pods produced by this
   Deployment

Example:

```yaml
images:
  nginx:
    repository: nginx
    tag: latest
    pullPolicy: Always

deployments:
  main:
    spec:
      pod:
        spec:
          containers:
            main:
              imageRef: nginx
```

will be rendered to:

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  annotations: {}
  labels:
    app.kubernetes.io/component: deployments-main
    app.kubernetes.io/instance: release-name
    app.kubernetes.io/managed-by: Helm
    app.kubernetes.io/version: none
    helm.sh/chart: simple-0.0.1
  name: release-name-main
spec:
  selector:
    matchLabels:
      app.kubernetes.io/component: deployments-main
      app.kubernetes.io/instance: release-name
  template:
    metadata:
      annotations: {}
      labels:
        app.kubernetes.io/component: deployments-main
        app.kubernetes.io/instance: release-name
        app.kubernetes.io/managed-by: Helm
        app.kubernetes.io/version: none
        helm.sh/chart: simple-0.0.1
    spec:
      containers:
      - image: nginx:latest
        imagePullPolicy: Always
        name: main
```


## DaemonSet

Same as [Deployment](#Deployment) preprocessor.

## StatefulSet

Same as [Deployment](#Deployment) preprocessor.

1. Same as [Deployment](#Deployment) preprocessor.
2. Field `spec.volumeClaimTemplates` is a map instead of list
   which keys and values are PersistentVolumeClaim template names and
   definitions. Annotations of the templates are not rendered.

Example:

```yaml
images:
  nginx:
    repository: nginx
    tag: latest
    pullPolicy: Always

statefulsets:
  main:
    related:
      services:
        main-headless:
          spec:
            clusterIP: None
    spec:
      serviceName: '{{ include "metachart.fullname" $ }}-main-headless'
      pod:
        spec:
          containers:
            main:
              imageRef: nginx
```

will be rendered to:

```yaml
---
apiVersion: v1
kind: Service
metadata:
  annotations: {}
  labels:
    app.kubernetes.io/component: statefulsets-main
    app.kubernetes.io/instance: release-name
    app.kubernetes.io/managed-by: Helm
    app.kubernetes.io/version: none
    helm.sh/chart: simple-0.0.1
  name: release-name-main-headless
spec:
  clusterIP: None
  selector:
    app.kubernetes.io/component: statefulsets-main
    app.kubernetes.io/instance: release-name
...
---
apiVersion: apps/v1
kind: StatefulSet
metadata:
  annotations: {}
  labels:
    app.kubernetes.io/component: statefulsets-main
    app.kubernetes.io/instance: release-name
    app.kubernetes.io/managed-by: Helm
    app.kubernetes.io/version: none
    helm.sh/chart: simple-0.0.1
  name: release-name-main
spec:
  selector:
    matchLabels:
      app.kubernetes.io/component: statefulsets-main
      app.kubernetes.io/instance: release-name
  serviceName: release-name-main-headless
  template:
    metadata:
      annotations: {}
      labels:
        app.kubernetes.io/component: statefulsets-main
        app.kubernetes.io/instance: release-name
        app.kubernetes.io/managed-by: Helm
        app.kubernetes.io/version: none
        helm.sh/chart: simple-0.0.1
    spec:
      containers:
      - image: nginx:latest
        imagePullPolicy: Always
        name: main
  volumeClaimTemplates: []
...
```

## Job

Field `spec.template` is replaced by the `spec.pod` consuming [Pod](#Pod)
resource

Example:

```yaml
images:
  alpine:
    repository: alpine
    tag: latest
    pullPolicy: Always

jobs:
  main:
    spec:
      pod:
        spec:
          containers:
            main:
              imageRef: alpine
```

will be rendered to:

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  annotations: {}
  labels:
    app.kubernetes.io/component: jobs-main
    app.kubernetes.io/instance: release-name
    app.kubernetes.io/managed-by: Helm
    app.kubernetes.io/version: none
    helm.sh/chart: simple-0.0.1
  name: release-name-main
spec:
  template:
    metadata:
      annotations: {}
      labels:
        app.kubernetes.io/component: jobs-main
        app.kubernetes.io/instance: release-name
        app.kubernetes.io/managed-by: Helm
        app.kubernetes.io/version: none
        helm.sh/chart: simple-0.0.1
    spec:
      containers:
      - image: alpine:latest
        imagePullPolicy: Always
        name: main
```

## CronJob

Field `spec.jobTemplate` is replaced by the `spec.job` consuming [Job](#Job)
resource

Example:

```yaml
images:
  alpine:
    repository: alpine
    tag: latest
    pullPolicy: Always

cronjobs:
  main:
    spec:
      schedule: "* * * * *"
      job:
        spec:
          pod:
            spec:
              containers:
                main:
                  imageRef: alpine
```

will be rendered to:

```yaml
apiVersion: batch/v1
kind: CronJob
metadata:
  annotations: {}
  labels:
    app.kubernetes.io/component: cronjobs-main
    app.kubernetes.io/instance: release-name
    app.kubernetes.io/managed-by: Helm
    app.kubernetes.io/version: none
    helm.sh/chart: simple-0.0.1
  name: release-name-main
spec:
  jobTemplate:
    metadata:
      annotations: {}
      labels:
        app.kubernetes.io/component: cronjobs-main
        app.kubernetes.io/instance: release-name
        app.kubernetes.io/managed-by: Helm
        app.kubernetes.io/version: none
        helm.sh/chart: simple-0.0.1
    spec:
      template:
        metadata:
          annotations: {}
          labels:
            app.kubernetes.io/component: cronjobs-main
            app.kubernetes.io/instance: release-name
            app.kubernetes.io/managed-by: Helm
            app.kubernetes.io/version: none
            helm.sh/chart: simple-0.0.1
        spec:
          containers:
          - image: alpine:latest
            imagePullPolicy: Always
            name: main
  schedule: '* * * * *'
```

## PodMonitor

If defined as a related resource, `spec.selector.matchLabels` field value
enforced to label selector of the parent resource and
`spec.namespaceSelector.matchNames` to the release namespace.

Example:

```yaml
images:
  nginx:
    repository: nginx
    tag: latest
    pullPolicy: Always

deployments:
  main:
    related:
      podmonitors:
        main:
          spec:
            #: Define empty to satisfy schema requirements
            #: Will be overridden by preprocessor
            selector: {}

            podMetricsEndpoints:
              - port: metrics
    spec:
      pod:
        spec:
          containers:
            main:
              imageRef: nginx
              ports:
                - name: metrics
                  containerPort: 8080
```

will be rendered to:

```yaml
---
apiVersion: apps/v1
kind: Deployment
metadata:
  annotations: {}
  labels:
    app.kubernetes.io/component: deployments-main
    app.kubernetes.io/instance: release-name
    app.kubernetes.io/managed-by: Helm
    app.kubernetes.io/version: none
    helm.sh/chart: simple-0.0.1
  name: release-name-main
spec:
  selector:
    matchLabels:
      app.kubernetes.io/component: deployments-main
      app.kubernetes.io/instance: release-name
  template:
    metadata:
      annotations: {}
      labels:
        app.kubernetes.io/component: deployments-main
        app.kubernetes.io/instance: release-name
        app.kubernetes.io/managed-by: Helm
        app.kubernetes.io/version: none
        helm.sh/chart: simple-0.0.1
    spec:
      containers:
        - image: nginx:latest
          imagePullPolicy: Always
          name: main
          ports:
            - containerPort: 8080
              name: metrics
...
---
apiVersion: monitoring.coreos.com/v1
kind: PodMonitor
metadata:
  annotations: {}
  labels:
    app.kubernetes.io/component: deployments-main
    app.kubernetes.io/instance: release-name
    app.kubernetes.io/managed-by: Helm
    app.kubernetes.io/version: none
    helm.sh/chart: simple-0.0.1
  name: release-name-main
spec:
  namespaceSelector:
    matchNames:
      - default
  podMetricsEndpoints:
    - port: metrics
  selector:
    matchLabels:
      app.kubernetes.io/component: deployments-main
      app.kubernetes.io/instance: release-name
...
```

## PodDisruptionBudget

If defined as a related resource, `spec.selector` field value enforced to label
selector of the parent resource.

Example:

```yaml
images:
  nginx:
    repository: nginx
    tag: latest
    pullPolicy: Always

deployments:
  main:
    related:
      poddisruptionbudgets:
        main:
          spec:
            maxUnavailable: 1
    spec:
      pod:
        spec:
          containers:
            main:
              imageRef: nginx
```

will be rendered to:

```yaml
---
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  annotations: {}
  labels:
    app.kubernetes.io/component: deployments-main
    app.kubernetes.io/instance: release-name
    app.kubernetes.io/managed-by: Helm
    app.kubernetes.io/version: none
    helm.sh/chart: simple-0.0.1
  name: release-name-main
spec:
  maxUnavailable: 1
  selector:
    matchLabels:
      app.kubernetes.io/component: deployments-main
      app.kubernetes.io/instance: release-name
...
---
apiVersion: apps/v1
kind: Deployment
metadata:
  annotations: {}
  labels:
    app.kubernetes.io/component: deployments-main
    app.kubernetes.io/instance: release-name
    app.kubernetes.io/managed-by: Helm
    app.kubernetes.io/version: none
    helm.sh/chart: simple-0.0.1
  name: release-name-main
spec:
  selector:
    matchLabels:
      app.kubernetes.io/component: deployments-main
      app.kubernetes.io/instance: release-name
  template:
    metadata:
      annotations: {}
      labels:
        app.kubernetes.io/component: deployments-main
        app.kubernetes.io/instance: release-name
        app.kubernetes.io/managed-by: Helm
        app.kubernetes.io/version: none
        helm.sh/chart: simple-0.0.1
    spec:
      containers:
      - image: nginx:latest
        imagePullPolicy: Always
        name: main
...
```

## Service

If defined as a related resource, `spec.selector` field value enforced to label
selector of the parent resource.

Example:

```yaml
images:
  nginx:
    repository: nginx
    tag: latest
    pullPolicy: Always

deployments:
  main:
    related:
      services:
        main:
          spec:
            ports:
              - port: 80
                targetPort: web
    spec:
      pod:
        spec:
          containers:
            main:
              imageRef: nginx
              ports:
                - containerPort: 80
                  name: web
```

will be rendered to:

```yaml
---
apiVersion: v1
kind: Service
metadata:
  annotations: {}
  labels:
    app.kubernetes.io/component: deployments-main
    app.kubernetes.io/instance: release-name
    app.kubernetes.io/managed-by: Helm
    app.kubernetes.io/version: none
    helm.sh/chart: simple-0.0.1
  name: release-name-main
spec:
  ports:
  - port: 80
    targetPort: web
  selector:
    app.kubernetes.io/component: deployments-main
    app.kubernetes.io/instance: release-name
...
---
apiVersion: apps/v1
kind: Deployment
metadata:
  annotations: {}
  labels:
    app.kubernetes.io/component: deployments-main
    app.kubernetes.io/instance: release-name
    app.kubernetes.io/managed-by: Helm
    app.kubernetes.io/version: none
    helm.sh/chart: simple-0.0.1
  name: release-name-main
spec:
  selector:
    matchLabels:
      app.kubernetes.io/component: deployments-main
      app.kubernetes.io/instance: release-name
  template:
    metadata:
      annotations: {}
      labels:
        app.kubernetes.io/component: deployments-main
        app.kubernetes.io/instance: release-name
        app.kubernetes.io/managed-by: Helm
        app.kubernetes.io/version: none
        helm.sh/chart: simple-0.0.1
    spec:
      containers:
      - image: nginx:latest
        imagePullPolicy: Always
        name: main
        ports:
        - containerPort: 80
          name: web
...
```
