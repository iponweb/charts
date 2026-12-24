# Resources

A set of resources supported by the chart

## external-secrets.io/v1

| Values file key | Kind | Preprocessor |
| --------------- | ---- | ------------ |
| clusterexternalsecrets   | ClusterExternalSecret | - |
| clustersecretstores   | ClusterSecretStore | - |
| externalsecrets   | ExternalSecret | - |
| secretstores   | SecretStore | - |


## external-secrets.io/v1alpha1

| Values file key | Kind | Preprocessor |
| --------------- | ---- | ------------ |
| clusterpushsecrets   | ClusterPushSecret | - |
| pushsecrets   | PushSecret | - |


## generators.external-secrets.io/v1alpha1

| Values file key | Kind | Preprocessor |
| --------------- | ---- | ------------ |
| acraccesstokens   | ACRAccessToken | - |
| beyondtrustworkloadcredentialsdynamicsecrets   | BeyondtrustWorkloadCredentialsDynamicSecret | - |
| cloudsmithaccesstokens   | CloudsmithAccessToken | - |
| clustergenerators   | ClusterGenerator | - |
| ecrauthorizationtokens   | ECRAuthorizationToken | - |
| fakes   | Fake | - |
| gcraccesstokens   | GCRAccessToken | - |
| githubaccesstokens   | GithubAccessToken | - |
| gitlabdeploytokens   | GitlabDeployToken | - |
| grafanas   | Grafana | - |
| mfas   | MFA | - |
| passwords   | Password | - |
| quayaccesstokens   | QuayAccessToken | - |
| sshkeys   | SSHKey | - |
| stssessiontokens   | STSSessionToken | - |
| uuids   | UUID | - |
| vaultdynamicsecrets   | VaultDynamicSecret | - |
| webhooks   | Webhook | - |