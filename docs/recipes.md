# Writing recipes

Recipes are trusted, line-based configuration files in `recipes/*.conf`.
They describe paths and compatibility choices but contain no executable shell
code and no downloadable commercial payloads.

Required keys:

| Key | Meaning |
| --- | --- |
| `ID` | Lowercase stable application identifier |
| `NAME` | User-facing name |
| `EXE` | Relative Windows executable path |
| `ARCH` | Wine architecture, usually `win32` or `win64` |
| `SOURCE_SUBDIR` | Optional top-level directory inside an archive |
| `REQUIRED_PATHS` | Semicolon-separated payload validation list |
| `RENDERER` | `dxvk` or `opengl` |
| `FRAME_LIMIT` | Optional DXVK frame limit |
| `DLL_OVERRIDES` | Wine DLL overrides |
| `SAVE_PATH` | Save path relative to the prefix; `{user}` is expanded |

Recipes must not:

- link to unauthorized game downloads;
- contain keys, passwords, serial numbers, or personal paths;
- assume a specific GPU model or Linux username;
- silently disable integrity or copy-protection checks;
- bundle binary patches without clear redistribution permission.

When contributing a recipe, document the legally obtained source format and
test both a clean installation and a missing-file failure.
