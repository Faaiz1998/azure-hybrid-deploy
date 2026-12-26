def call(String account, String file) {
  withCredentials([
    usernamePassword(credentialsId: 'azure-sp', usernameVariable: 'AZ_ID', passwordVariable: 'AZ_SECRET'),
    string(credentialsId: 'azure-tenant', variable: 'AZ_TENANT')
  ]) {
    withEnv(["ACCOUNT=${account}", "FILE=${file}"]) {
      sh 'az login --service-principal -u "$AZ_ID" -p "$AZ_SECRET" --tenant "$AZ_TENANT" --allow-no-subscriptions -o none'
      sh 'az storage blob upload --auth-mode login --account-name "$ACCOUNT" -c artifacts -f "$FILE" -n "$FILE" -o none'
    }
  }
}
