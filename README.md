# EduQR 5.0

Sistema de controle de atividades escolares por QR Code – ECIT Gertrudes Leite.

## Implantação

1. Enviar os arquivos da distribuição EduQR 5.0 para a raiz do repositório, incluindo `index.html`, `cloud.js`, `config.js`, `merge.js`, `validate.js`, `manifest.json`, `sw.js` e os dois ícones PNG.
2. Em Settings > Pages, selecionar Deploy from a branch, `main` e `/ (root)`.
3. Configurar um projeto Supabase, aplicar o `schema.sql` da distribuição e preencher `config.js` somente com a URL e a chave pública publishable/anon. Nunca publicar a chave service_role, senhas ou dados escolares.
4. Testar autenticação, isolamento entre contas, câmera HTTPS e sincronização em dispositivos reais usando dados fictícios.

Endereço previsto: https://afonsoquirino1-lgtm.github.io/eduqr/

**Estado:** inicialização do repositório. Aplicação e banco online ainda não implantados.

## EduQR 6.0 — Portal do estudante

Execute `portal-migration.sql` no SQL Editor do Supabase uma vez. Não execute novamente o schema inicial. No painel autenticado do professor, sincronize os dados e abra Cartões QR. Emita um código individual e entregue-o de forma privada, separadamente do QR Code. A emissão substitui o código anterior; a revogação bloqueia consultas futuras. Os cartões novos abrem `estudante.html` com identificadores no fragmento do endereço; os antigos permanecem válidos no leitor do professor. O portal não grava dados nem armazena o código de acesso permanentemente. O código aleatório de 96 bits é mais longo que um PIN numérico por segurança. A migração não altera os registros existentes. Teste a consulta com estudantes fictícios, código incorreto, código de outro estudante, revogação, sincronização e isolamento de dados antes do uso real. Consulte somente após confirmar publicação e migração.
