# Checklist de montagem de quadros de medição

Sistema em um único arquivo (`index.html`) + banco no Supabase. Não precisa de build nem de Node.

## 1. Supabase (10 minutos)

1. Crie um projeto em https://supabase.com.
2. Vá em **SQL Editor**, cole todo o conteúdo de `supabase.sql` e clique em **Run**.
   Isso cria as tabelas, as regras de segurança, o armazenamento privado (`quadros`) e o checklist inicial.
   Se o banco já foi criado antes desta alteração, execute também `migracao-remover-campos-identificacao.sql` no SQL Editor para remover os campos antigos.
3. Vá em **Authentication → Users → Add user → Create new user**:
   - E-mail: use o endereço da pessoa responsável pelo sistema.
   - Senha: defina uma senha forte e exclusiva.
   - Marque **Auto Confirm User**.
4. Em **Authentication → Sign In / Providers → Email**, desative **Allow new users to sign up** para ninguém criar conta sozinho.
5. Em **Project Settings → API**, copie a **Project URL** e a chave **anon public**.

### Contas de acesso
Não reutilize senhas de exemplo nem coloque credenciais no código ou no GitHub. Para cada pessoa da equipe ter seu login, crie um usuário com uma senha forte: o checklist grava quem marcou cada item.

## 2. Configurar o site

Abra `index.html` e troque no topo do `<script>`:

```js
const SUPABASE_URL = 'COLE_AQUI_A_PROJECT_URL';
const SUPABASE_KEY = 'COLE_AQUI_A_ANON_PUBLIC_KEY';
```

A chave `anon` pode ficar no código: quem protege os dados são as regras (RLS) do `supabase.sql`, que só liberam usuários logados.

## 3. Publicar na Vercel

- **Mais simples:** coloque a pasta num repositório do GitHub → Vercel → **Add New Project** → importe → **Deploy** (sem framework, sem comando de build).
- **Ou pelo terminal:** dentro da pasta, rode `npx vercel` e depois `npx vercel --prod`.

## Como usar

- **Novo quadro:** preenche as características, escolhe montador e responsável e salva. O checklist padrão é copiado para o quadro.
- **Checklist:** tocar no item aciona o "disjuntor" (marca e já salva); tocar de novo desmarca e salva. Fica registrado quando e quem marcou. A barra mostra o progresso, e em 100% o quadro vira *Concluído*.
- **Características:** salvam sozinhas ao mudar qualquer campo.
- **Fotos e PDF:** envie dentro do quadro. Os arquivos são privados (só quem está logado vê).
- **Equipe:** cadastre, renomeie ou desative montadores e responsáveis. Desativar mantém o histórico.
- **Checklist padrão:** adicione ou desative itens. Só vale para quadros novos; os antigos mantêm o checklist que tinham.
- **Consulta futura:** a tela inicial lista todos os quadros com busca por identificação, cliente ou obra.
