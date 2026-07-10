{
  content, 
  lib, 
  metadata, 
  raw,
  siteMetadata, 
  ...
}:

<html>{lang=siteMetadata.lang; prefix = "og: https://ogp.me/ns#";}
  <head>
    <meta.>{ property = "og:title"; content = "${metadata.title}"; }
    <meta.>{ property = "og:type"; content = "article"; }
    <title>"${siteMetadata.title}${lib.optionalString (metadata ? title) " - ${metadata.title}"}"<.title>
  <.head>
  <body><h1>"Hello"<.h1>(raw content)<.body>
<.html>
