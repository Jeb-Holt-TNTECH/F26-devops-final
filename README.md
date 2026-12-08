# URL Shortener — Automated Deployment

Deploy the provided Express application on a Debian or Ubuntu Google Cloud VM using Docker and Ansible.

## Local Docker test

```sh
docker build -t url-shortener .
docker run -d --name url-shortener -p 3000:3000 url-shortener
curl -i http://localhost:3000/
docker rm -f url-shortener
```

The Dockerfile retains the Node image tag specified in the supplied template. Confirm that this tag is available before deployment.

## Ansible deployment

Install Ansible on the control machine and run:

```sh
ansible-galaxy collection install community.docker
```

Set the VM address and SSH username in `inventory.ini`. Set `repo_url` in `deploy.yml` to your public fork containing these committed files. Set `repo_branch` to your fork's branch (master by default). Configure SSH access and sudo privileges on the target VM. For external access, permit TCP 3000 in the applicable Google Cloud firewall and use the external address in `base_url`.

```sh
ansible -i inventory.ini webservers -m ping
ansible-playbook -i inventory.ini deploy.yml
ansible-playbook -i inventory.ini deploy.yml
```

The playbook installs Docker and Git, enables Docker, checks out the repository, builds an image tagged with the Git revision, and starts a single named container. New commits produce new image tags and cause the container to be updated. No manual Docker setup is required on the target.

## Verification

SSH into the target VM and run these commands in order, using a fresh application instance or a URL not previously shortened.

```sh
# 1: HTTP 200 and HTML
curl -i http://localhost:3000/
# 2: HTTP 201 and a shortened URL
curl -i -X POST http://localhost:3000/api/shorten -H 'Content-Type: application/json' -d '{"url":"https://example.com"}'
# 3: HTTP 200 and the same shortened URL
curl -i -X POST http://localhost:3000/api/shorten -H 'Content-Type: application/json' -d '{"url":"https://example.com"}'
# 4: HTTP 302, Location: https://example.com/
# Replace GENERATED_ID with the actual code from test 2.
curl -i http://localhost:3000/GENERATED_ID
# 5: HTTP 400 and JSON error
curl -i -X POST http://localhost:3000/api/shorten -H 'Content-Type: application/json' -d '{"url":"not-a-url"}'
```

The supplied server does not include the `existing` field described in the exam; status codes and matching short URLs demonstrate duplicate prevention without modifying the source. Links are stored in memory and lost when the container restarts.
