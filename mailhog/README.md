# MailHog

Development mail catcher: it accepts SMTP on port 1025 and shows the messages in
a web UI on port 8025. It keeps everything in memory and has no authentication.

Do not use it for production mail and do not put real recipients in it. The
project has been unmaintained since 2020; the base pins the `v1.0.1` image by
digest.

The `default` overlay creates the namespace, the `Deployment` and the `Service`.
It does not create a `Route`.

The `route` overlay adds an edge-terminated `Route` with no authentication and no
`host`, so the router serves the UI to anyone who can reach it. Use it only on a
lab cluster where that exposure is acceptable, and delete the Route when you are
done.
