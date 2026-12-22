# Phase 3: validation

```bash
docker run --rm -v "$PWD/infra:/src:ro" --entrypoint sh hashicorp/terraform:latest -c \
  'cp -r /src /w && cd /w && terraform fmt -check && terraform init -backend=false -input=false > /dev/null && terraform validate'
git ls-files infra
```

- [ ] `terraform validate` prints `Success! The configuration is valid.` and `fmt -check` lists no files
- [ ] `git ls-files infra` prints only `infra/main.tf`
