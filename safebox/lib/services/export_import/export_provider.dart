enum ExportProvider {
  google({'name','url','username','password','note'}),
  yandex({'title','url','username','password','comment'}),
  bitwarden({'folder','favorite','type','name','notes','fields','login_uri','login_username','login_password','login_totp'}),
  keepass({'Group','Title','Username','Password', 'URL','Notes'});

  final Set<String> headers;

  const ExportProvider(this.headers);
}