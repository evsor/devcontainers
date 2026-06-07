.[0] as $base | .[1] as $lang |
{
  name: $lang.name,
  image: $lang.image,
  mounts: $base.mounts,
  customizations: {
    vscode: {
      extensions: ($base.customizations.vscode.extensions + $lang.customizations.vscode.extensions)
    }
  },
  postCreateCommand: $base.postCreateCommand
}
