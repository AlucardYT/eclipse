# Traduções / Translations

O shell é escrito em inglês. Cada tradução é um arquivo JSON com o código do idioma no nome
(`pt_BR.json`, `es.json`, `fr.json`): a chave é o texto em inglês e o valor é a tradução.

```json
{
 "@language": "Español",
 "@authors": "Seu nome",
 "Settings": "Ajustes",
 "Turn on": "Activar",
 "%1 of %2 texts translated (%3%)": "%1 de %2 textos traducidos (%3%)",
 "%n notification": ["%n notificación", "%n notificaciones"]
}
```

- Texto vazio (`""`) fica em inglês, então dá para traduzir aos poucos.
- `%1`, `%2`, `%n` são trocados por valores: mantenha-os na tradução.
- Plurais são uma lista: `[singular, plural]`.
- Chaves com `@` são dados do arquivo: o nome do idioma e quem traduziu.

## Fazer a sua

Em **Configurações → Idioma → Traduções**:

- **Nova tradução**: digite o código (`es`, `fr`, `de`, `pt_PT`) e clique em **Criar**. O arquivo
  é criado em `~/.config/eclipse/translations/` com todos os textos e abre no editor.
- **Personalizar / Editar**: copia uma tradução que já vem com o shell para essa pasta, para você
  mudar o que quiser. O que estiver lá vale por cima do arquivo do shell, texto por texto.

Ao salvar, o shell recarrega na hora. Para mandar a tradução para o projeto, coloque o arquivo
nesta pasta (`shell/i18n/`).

`template.json` tem todos os textos com a tradução vazia: é o ponto de partida de um idioma novo.

## Para quem mexe no código

Textos visíveis passam por `Tr.tr("...")` (e `trN`, `trCtx`, `mark*`). Depois de adicionar ou mudar
textos, rode:

```sh
python utils/scripts/i18n-extract.py        # atualiza pt_BR.json e template.json, lista o que falta
python utils/scripts/i18n-extract.py es     # o mesmo para es.json
python utils/scripts/i18n-extract.py --check
```
