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
curl -i http://localhost:3000/GENERATED_ID
# 5: HTTP 400 and JSON error
curl -i -X POST http://localhost:3000/api/shorten -H 'Content-Type: application/json' -d '{"url":"not-a-url"}'
```

## AI Assistance
When completing this program, I had to rely on AI for a very important problem I ran into. I was unable to access my Google Cloud, and because of such, I was not able to actually execute these commands and test for the results. As such, I had to pass the AI my program to check and make sure that my program actually worked the way it was supposed to. In the end, it did show me a couple of errors I had in my original setup, but I was primarily using it for the sake of trying to retrieve and test results while I lacked a capacity to actually test them on my Google Cloud setup.

Prompt: "Can you give me what the projected terminal outputs would be for the program files I provided? If I programmed it correctly, it should have given 5 curl test results"

Response: "Based on the actual `server.js` and `deploy.yml` in your uploaded repository, these are the **five projected terminal outputs** following a successful deployment.

For these examples, I am assuming:

- The container is successfully running on port `3000`.
- The application has just started, with no previously shortened URLs.
- `<VM_IP>` represents your Google Cloud VM's IP address.
- `a3f291` represents a randomly generated identifier that remains consistent between tests.

These are projected outputs derived from your source code, not captured results from a live deployment. Variable HTTP headers have been omitted.

## **Test 1: Verify the application is running**

**Command:**

```
curl -i http://localhost:3000/
```

**Projected terminal output:**

```
HTTP/1.1 200 OK
X-Powered-By: Express
Accept-Ranges: bytes
Cache-Control: public, max-age=0
Content-Type: text/html; charset=utf-8
Content-Length: 3884
Connection: keep-alive

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>URL Shortener</title>
```

The remaining contents of `public/index.html` would follow.

**Projected result: PASS**

Your application serves the frontend through `express.static()`.

## **Test 2: Create a shortened URL**

**Command:**

```
curl -i -X POST http://localhost:3000/api/shorten \
  -H 'Content-Type: application/json' \
  -d '{"url":"https://example.com"}'
```

**Projected terminal output:**

```
HTTP/1.1 201 Created
X-Powered-By: Express
Content-Type: application/json; charset=utf-8
Connection: keep-alive

{"originalUrl":"https://example.com/","shortUrl":"http://<VM_IP>:3000/a3f291"}
```

**Projected result: Functional pass, missing expected property.**

The application correctly generates a shortened URL and returns HTTP 201. However, your provided `server.js` does not include `"existing":false` in its response.

## **Test 3: Verify duplicate prevention**

**Command:**

```
curl -i -X POST http://localhost:3000/api/shorten \
  -H 'Content-Type: application/json' \
  -d '{"url":"https://example.com"}'
```

**Projected terminal output:**

```
HTTP/1.1 200 OK
X-Powered-By: Express
Content-Type: application/json; charset=utf-8
Connection: keep-alive

{"originalUrl":"https://example.com/","shortUrl":"http://<VM_IP>:3000/a3f291"}
```

**Projected result: Functional pass, missing expected property.**

The application correctly returns the same identifier instead of generating a new one. However, the response does not contain `"existing":true`.

## **Test 4: Verify redirection**

**Command:**

```
curl -i http://localhost:3000/a3f291
```

**Projected terminal output:**

```
HTTP/1.1 302 Found
X-Powered-By: Express
Location: https://example.com/
Vary: Accept
Content-Type: text/plain; charset=utf-8
Content-Length: 42
Connection: keep-alive

Found. Redirecting to https://example.com/
```

**Projected result: PASS**

Your application correctly retrieves the original URL from memory and issues an HTTP 302 redirect.

## **Test 5: Verify invalid input handling**

**Command:**

```
curl -i -X POST http://localhost:3000/api/shorten \
  -H 'Content-Type: application/json' \
  -d '{"url":"not-a-url"}'
```

**Projected terminal output:**

```
HTTP/1.1 400 Bad Request
X-Powered-By: Express
Content-Type: application/json; charset=utf-8
Connection: keep-alive

{"error":"Please provide a valid HTTP or HTTPS URL."}
```

**Projected result: PASS**

Your application catches the invalid URL and returns the appropriate HTTP error response.

## **Summary of projected test results**

Expected HTTP status checks

# **5/5**

Exact exam requirement matches

# **3/5**

**Test 1: Application running**

200 OK

Pass

**Test 2: Create shortened URL**

201 Created

Partial

**Test 3: Duplicate prevention**

200 OK

Partial

**Test 4: URL redirection**

302 Found

Pass

**Test 5: Invalid input handling**

400 Bad Request

Pass

Source-code projections only. Live deployment remains unverified.

The important distinction is that **all five tests should return their correct HTTP status codes**, assuming successful deployment. The only discrepancies in the application responses are the missing `existing` Boolean properties in Tests 2 and 3, which originate from the provided application code rather than your Docker or Ansible configuration."