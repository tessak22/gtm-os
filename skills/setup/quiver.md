# Setup with hosted Quiver

Step 2a of setup, when the person answers yes to hosted Quiver.

1. If they do not have an account yet: send them to https://www.quivergtm.dev/ to sign up, and tell them to finish Quiver's onboarding there. Quiver's onboarding builds their product context and competitor list, so you will not interview them about those here. Wait until they say it is done.
2. Ask them to paste their workspace URL (it looks like `https://<workspace>.quivergtm.dev`).
3. In `os.conf`, add for this product: `QUIVER_<p>="hosted"` and `QUIVER_URL_<p>="<workspace url>"` (with `<p>` the product name, hyphens as underscores).
4. The Quiver API key. Tell them to copy their workspace's Quiver API key (`docs/quiver.md` shows where). Then have them open the Terminal app and paste one line, which you write out with the real folder path (get it with `pwd`):
   ```
   cd "<this folder>" && system/secret set quiver-<product>
   ```
   It asks for the key without showing it. They paste it and press Enter. You never see it.
5. Connect Quiver to Claude Code so jobs can use its tools. Give them a second line for the Terminal app (it reads the key from their secret store, so they do not paste it again):
   ```
   cd "<this folder>" && claude mcp add --transport http quiver-<product> "<workspace url>/api/mcp" --header "Authorization: Bearer $(system/secret get quiver-<product>)"
   ```
   Tell them plainly: this writes the Quiver API key in plain text into their Claude Code settings file (`~/.claude.json`). It stays on this computer and is not in this folder; GTM OS keeps no keys in this repo. If they rotate the Quiver API key, they save the new one with `system/secret set quiver-<product>` and run this line again.
6. Verify: run `system/store context <product>`. Success prints their product context. Exit 3 (`Quiver unreachable`) means the URL or key is wrong: check the URL in `os.conf`, then have them run step 4 again.
7. Tell them: with Quiver, `competitor-watch` is skipped, because Quiver watches competitors. If they had filled in `profile/` before, they can paste those files into Quiver's onboarding; GTM OS does not write context into Quiver itself.
