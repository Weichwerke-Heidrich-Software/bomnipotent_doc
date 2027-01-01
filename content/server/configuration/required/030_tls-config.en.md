+++
title = "TLS Config"
slug = "tls-config"
weight = 30
description = "Learn how to configure TLS for BOMnipotent Server, including setting up certificates and keys, to ensure secure HTTPS communication."
+++

> The TLS section of the config file **does not** support hot reloading. You will need to restart the server after modifying it. Only the *contents* of the [certificate files](#renewing-the-certificate-files) are reloaded while the server is running.

## What is TLS?

> This section serves to give people who never had to deal with TLS a broad understanding of the process. Feel free to skip ahead to the [section about configuration](#tls-configuration).

Transport Layer Security (TLS), sometimes also called by its legacy name Secure Socket Layer (SSL), is what puts the "S" in "HTTPS". It is a very sophisticated, smart and widely used method for end-to-end encrypting of communication over the internet, but it can also lead to a lot of head scratching.

In very broad terms, TLS works as outlined in the following paragraphs:

Your server generates a pair of secret and public key. Anyone can use the public key to either *en*crypt a message that only the secret key can *de*crypt, or to *de*crypt a message that was *en*crypted with the secret key.

When a client reaches out to your sever asking for encryption, the latter responds by sending a TLS certificate. It contains several important field:
- Your severs public key, which the client can now use to send messages only the server can read.
- The domain(s) this certificate is valid for. These are usually stored in the field "Subject Alternative Names" (SAN), and are meant to ensure that the client is really talking to the address it wanted to reach.
- A digital signature, cryptographically proving that the certificate was not altered along the way.
- Many more. Just have a look at any certificate in your browser.

The digital signature is *not* created with the server's secret key, because the client does not trust that key yet. Instead, there are some (several hundred) public keys stored on your machine that belong to so called "Root Certificate Authorities". The job of these is to sign server certificates after they have verified that the bearer of the secret key is also the owner of the domains they claim.

For practical reasons the root CAs usually do not directly sign a server certificate, but rather an intermediate certificate, which is then used to sign the final certificate.

All in all, the chain of trust thus looks like this:
1. The Client trusts the root CA.
1. The root CA trusts the intermediate CA.
1. The intermediate CA trusts the server.

Thus, the client decides to trust the server and establish an encrypted connection.

## TLS Configuration

Because BOMnipotent is secure-by-default, it requires you to make at least one statement about TLS encryption. The `tls` section of your [configuration file]({{% relref "/server/configuration/010_config-file" %}}) accepts the following fields:

```toml
[tls]
http_mode = "off" # Optional, alternatives are "redirect" and "serve"
hsts_max_age_secs = 300 # Optional, is not set by default
certificate_chain_path = "your-chain.crt"
secret_key_path = "your-key.pem"
```

To offer encrypted connections, the server needs a TLS certificate. There are two ways to provide one:
- You take care of the certificate yourself, and provide the paths to its files. If you set either the [certificate_chain_path](#certificate_chain_path) or the [secret_key_path](#secret_key_path), you will also need to set the other. Furthermore, the server checks if there is a mismatch between the two.
- The server [obtains and renews the certificate automatically](#automatic-certificates).

One of them is *required*, unless you explicitly allow unencrypted connections by setting [http_mode](#http_mode) to "serve" (because the server could not offer any connection otherwise).

### http_mode

This optional field determines how your BOMnipotent Server handles unencrypted connections. It is available starting with version 2.4.0, and accepts the following values:

| Value | Meaning |
|---|---|
| `"off"` | The server does not accept unencrypted connections. This is the default. |
| `"redirect"` | The server redirects unencrypted requests to HTTPS. |
| `"serve"` | The server answers unencrypted requests just like encrypted ones. |

> The default port for HTTP is 8080, but it can be [freely configured]({{% relref "/server/configuration/optional/060_port-binding" %}}).

#### serve

This makes sense if your server is running behind a reverse proxy, and is communicating to it only over the local network. In this setup, the server is not directly reachable from the internet, so the reverse proxy can handle encryption for it.

Please note that the [OASIS CSAF Standard](https://docs.oasis-open.org/csaf/csaf/v2.0/os/csaf-v2.0-os.html#713-requirement-3-tls) requires that the access to your CSAF documents is encrypted!

#### redirect

This is useful if your server is directly reachable from the internet, because users who enter your domain without `https://` still end up at the right place. The server redirects them to the same path on your configured [domain]({{% relref "/server/configuration/required/020_domain" %}}), which has to start with `https://`. Only the [health endpoints]({{% relref "/server/configuration/optional/070_monitoring#health" %}}) and the requests of a certificate authority are still answered directly.

For this to work, the HTTP port has to be reachable from the outside. In your compose file, publish it in addition to the HTTPS port:
```yaml
    ports:
      - target: 8443
        published: 443
      - target: 8080
        published: 80
```

> [!IMPORTANT]
> Do not use "redirect" behind a reverse proxy that handles the encryption. The proxy forwards all requests via HTTP, so they would be redirected to the proxy again and again. Configure the redirect in the proxy instead.

The redirect is permanent (status code 308). Browsers may remember it, and continue to use HTTPS even after you have changed the setting back.

### allow_http

This field is deprecated since version 2.4.0. It still works, but the server logs a warning. Replace it with [http_mode](#http_mode):
- `allow_http = true` becomes `http_mode = "serve"`.
- `allow_http = false` becomes `http_mode = "off"`, or can be removed.

Setting both fields is an error. Server versions before 2.4.0 only know `allow_http`.

### hsts_max_age_secs

If you set this optional field, the server adds the header [Strict-Transport-Security](https://developer.mozilla.org/en-US/docs/Web/HTTP/Reference/Headers/Strict-Transport-Security) (HSTS) to its responses over HTTPS. It tells browsers to exclusively use HTTPS for your domain during the given number of seconds. This prevents an attacker from luring your users to an unencrypted connection. It is available starting with version 2.4.0.

> [!IMPORTANT]
> Until the time is over, browsers refuse to open your domain via HTTP or with an invalid certificate, on any port, and users cannot skip the warning. Begin with a small value like 300, and only increase it once everything works reliably.

Removing the field does not affect browsers that have already received the header. To make them forget it, set the value to 0. This takes effect with their next visit via HTTPS.

The field requires that the server offers HTTPS itself. If a reverse proxy handles the encryption, the proxy has to send the header.

### secret_key_path

The value of `secret_key_path` needs to point to a file that is reachable for BOMnipotent server. One common value is:
```toml
secret_key_path = "/etc/ssl/private/<yourdomain>_private_key.key"
```

> If your BOMnipotent Server is running inside a docker container, you may want to bind mount the container directory `/etc/ssl` to the directory with the same name on the host.
>
> The official container does not run as root, so you also need to [grant it read access]({{% relref "/server/setup/starting/010_docker-compose#file-permissions" %}}) to your secret key.

The file needs to be an [ASCII-armoured](https://openpgp.dev/book/armor.html) secret key in [PEM-Format](https://en.wikipedia.org/wiki/Privacy-Enhanced_Mail). Luckily, this is the format you typically receive when obtaining a TLS certificate.

The contents of the file could for example look like this:
``` {wrap="false" title="secret key"}
-----BEGIN PRIVATE KEY-----
MC4CAQAwBQYDK2VwBCIEIHru40FLuqgasPSWDuZhc5b2EhCGGcVC+j3DuAqiw0/m
-----END PRIVATE KEY-----
```

> This is the secret key from a certificate generated for the BOMnipotent integration tests.

### certificate_chain_path

Likewise, the `certificate_chain_path` needs to point to a file reachable by BOMnipotent Server. A typical location is:
```toml
certificate_chain_path = "/etc/ssl/certs/<yourdomain>-fullchain.crt"
```

The chain needs to contain all certificates in the chain of trust concatenated together, **beginning** with the one for **your sever** and **ending** with the **root certificate authority**.

The contents of the full certificate chain for the integration test looks like this:
``` {wrap="false" title="certificate chain"}
-----BEGIN CERTIFICATE-----
MIIB8jCCAaSgAwIBAgIBAjAFBgMrZXAwPTELMAkGA1UEBhMCREUxHDAaBgNVBAoT
E0JPTW5pcG90ZW50IFRlc3QgQ0ExEDAOBgNVBAMTB1Rlc3QgQ0EwHhcNMjUwMzA1
MTMxNzEwWhcNMjUwNDI0MTMxNzEwWjBFMQswCQYDVQQGEwJERTEgMB4GA1UEChMX
Qk9Nbmlwb3RlbnQgVGVzdCBTZXJ2ZXIxFDASBgNVBAMTC1Rlc3QgU2VydmVyMCow
BQYDK2VwAyEAMzw8ZVgiuP3bSwh+xcBXu62ORwakr/D+s0XQks1BTFOjgcAwgb0w
DAYDVR0TAQH/BAIwADBIBgNVHREEQTA/gglsb2NhbGhvc3SCCTEyNy4wLjAuMYIT
c3Vic2NyaXB0aW9uX3NlcnZlcoISYm9tbmlwb3RlbnRfc2VydmVyMBMGA1UdJQQM
MAoGCCsGAQUFBwMBMA4GA1UdDwEB/wQEAwIGwDAdBgNVHQ4EFgQUC/RAGubXMfx1
omYTXChtqneWDLcwHwYDVR0jBBgwFoAUStstIFLzDjBSHYSsSr9hSgRVZT4wBQYD
K2VwA0EAXN/6PpJQ0guaJq67kdKvPhgjWVdfxxeCAap8i24R39s7XxNz5x5lPyxA
DQG63NS/OED43+GfpkUguoKxfZLBBA==
-----END CERTIFICATE-----
-----BEGIN CERTIFICATE-----
MIIBazCCAR2gAwIBAgIBATAFBgMrZXAwPTELMAkGA1UEBhMCREUxHDAaBgNVBAoT
E0JPTW5pcG90ZW50IFRlc3QgQ0ExEDAOBgNVBAMTB1Rlc3QgQ0EwHhcNMjUwMzA1
MTMxNzEwWhcNMjUwNjEzMTMxNzEwWjA9MQswCQYDVQQGEwJERTEcMBoGA1UEChMT
Qk9Nbmlwb3RlbnQgVGVzdCBDQTEQMA4GA1UEAxMHVGVzdCBDQTAqMAUGAytlcAMh
AIoFFlU/ADa77huqAb5aBY9stDwzzDd/Tdocb9RZDBG2o0IwQDAPBgNVHRMBAf8E
BTADAQH/MA4GA1UdDwEB/wQEAwIBBjAdBgNVHQ4EFgQUStstIFLzDjBSHYSsSr9h
SgRVZT4wBQYDK2VwA0EARYL+v9oDGjaSW5MhjjpQUFXnAVMFayaKFfsfbbkmTkv4
+4SRWFb4F/UULlbbvlskSgt8jAaaTSk7tu/iX67YDw==
-----END CERTIFICATE-----
```

The first certificate (`MIIB8j...`) authenticates the server, the second one (`MIIBaz...`) is that of the root CA.

> There is no intermediate certificate authority here because it is not required for the tests. In your productive environment with real certificates you will most likely need to add an intermediate certificate in the middle.

### Renewing the Certificate Files

Certificates expire, and thus need to be replaced regularly. Starting with version 2.4.0, BOMnipotent Server notices when the contents of the two files change, and uses the new certificate after a few seconds. Existing connections are not interrupted. Older versions have to be restarted.

If the new files cannot be read, are invalid, or do not match each other, the server logs an error and continues to use the previous certificate. To get notified before a certificate expires, you can monitor the [metric]({{% relref "/server/configuration/optional/070_monitoring#metrics" %}}) `tls_certificate_expiry_timestamp_seconds`.

> If your server is running inside a docker container, mount the **directories** that contain the files instead of the files themselves. Otherwise, the container may not see the new files.

## Automatic Certificates

Starting with version 2.4.0, BOMnipotent Server can obtain its TLS certificate from a certificate authority (CA), and renew it in time, without any other tools. It uses the protocol [ACME](https://datatracker.ietf.org/doc/html/rfc8555), which is supported by [Let's Encrypt](https://letsencrypt.org/) and several other CAs.

An empty section is enough to get a certificate from Let's Encrypt for your configured [domain]({{% relref "/server/configuration/required/020_domain" %}}):
```toml
[tls.acme]
```
This section replaces `certificate_chain_path` and `secret_key_path`. Combining them is an error.

> [!IMPORTANT]
> By configuring this section, you agree to the terms of service of the CA. Those of Let's Encrypt are available [on their website](https://letsencrypt.org/repository/).

### Prerequisites

- The CA has to be able to reach your server from the internet under its domain: on port 443 by default, or on port 80 for the [challenge](#challenge) "http-01".
- Your server has to be able to reach the CA via HTTPS.
- The domain has to be a host name. IP addresses and wildcards are not supported.

If a reverse proxy handles the encryption, it also needs to have the certificate. Do not use this section in that case.

### Options

All fields are optional:
```toml
[tls.acme]
contact = "mailto:admin@example.com"
staging = false # Default is false
challenge = "tls-alpn-01" # This is the default, the alternative is "http-01"
additional_domains = ["www.example.com"] # Default is an empty list
directory = "https://acme.example.com/directory" # Default is Let's Encrypt
external_account = { key_id = "your-key-id", hmac_key = "${ACME_HMAC_KEY}" }
trusted_root = "/etc/bomnipotent_server/configs/ca_root.pem"
```

#### contact

An email address under which the CA can reach you, beginning with `mailto:`. Some CAs require it.

If you have also configured [SMTP]({{% relref "/server/configuration/required/040_smtp" %}}), BOMnipotent Server sends an email to this address when it fails to get a certificate. Short disruptions, for example because the CA is temporarily unreachable, are not reported. As long as the problem persists, you receive about one email per day.

#### staging

Let's Encrypt [limits](https://letsencrypt.org/docs/rate-limits/) how many certificates you can get, and how many attempts may fail. To try out your setup, set this field to true. The server then uses the [staging environment](https://letsencrypt.org/docs/staging-environment/), which has much higher limits, but whose certificates are not trusted by browsers. Once that works, remove the field and restart the server.

#### challenge

This determines how the CA [checks](https://letsencrypt.org/docs/challenge-types/) that the domain belongs to your server:
- "tls-alpn-01": The CA connects to port 443, which has to lead to the HTTPS port of BOMnipotent Server. Another service must not terminate the TLS connection on the way.
- "http-01": The CA connects to port 80, which has to lead to the HTTP port of BOMnipotent Server. This requires that [http_mode](#http_mode) is "redirect" or "serve".

#### additional_domains

Further host names for which the certificate should be valid. The CA checks each of them, so all of them have to lead to your server.

#### directory

The address of the ACME directory of your CA, if you do not want to use Let's Encrypt. It has to start with `https://`, and cannot be combined with `staging`.

#### external_account

Some CAs require that you create an account with them first. They then provide you with a key ID and an HMAC key, which is encoded as base64url. The latter is a secret, so it is best practice to [reference an environment variable]({{% relref "/server/configuration/010_config-file#environment-variables" %}}).

#### trusted_root

Only needed for an internal CA whose ACME server uses a certificate that your operating system does not trust. The field contains the path to a PEM file with exactly one root certificate.

### What to Expect

The server orders the first certificate as soon as it has started and the database is ready. This typically takes a few seconds, during which HTTPS connections fail. The log tells you when it is done:
``` {wrap="false" title="output"}
[INFO] Now using the ACME certificate for bomnipotent.example.com, valid until 2027-04-01T09:30:00Z.
```

The server renews the certificate when the CA suggests it, or otherwise after two thirds of its lifetime. This does not interrupt any connections.

If an order fails, the server logs the reason and the time of the next attempt. To stay within the limits of the CA, it waits for 20 minutes after the first failed check of your domain, and longer after further ones. Without a valid certificate it is at most one hour. Restarting the server does not shorten this time.

> A health check via HTTPS only succeeds once there is a certificate. If [http_mode](#http_mode) is "redirect" or "serve", you can check `http://127.0.0.1:8080/health` instead.

The certificate, its secret key and the ACME account are stored in the database, so they survive a restart. Use a [master key]({{% relref "/server/configuration/optional/080_master-key" %}}) to encrypt the secrets among them. The server logs a warning if there is none.
