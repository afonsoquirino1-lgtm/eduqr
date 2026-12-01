# EduQR 5.0

Sistema de controle de atividades escolares por QR Code – ECIT Gertrudes Leite.

## Implantação

1. Enviar os arquivos da distribuição EduQR 5.0 para a raiz do repositório, incluindo `index.html`, `cloud.js`, `config.js`, `merge.js`, `validate.js`, `manifest.json`, `sw.js` e os dois ícones PNG.
2. Em Settings > Pages, selecionar Deploy from a branch, `main` e `/ (root)`.
3. Configurar um projeto Supabase, aplicar o `schema.sql` da distribuição e preencher `config.js` somente com a URL e a chave pública publishable/anon. Nunca publicar a chave service_role, senhas ou dados escolares.
4. Testar autenticação, isolamento entre contas, câmera HTTPS e sincronização em dispositivos reais usando dados fictícios.

Endereço previsto: https://afonsoquirino1-lgtm.github.io/eduqr/

**Estado:** inicialização do repositório. Aplicação e banco online ainda não implantados.
