# Twingate

## About

Run a Twingate connector to access your local network remotely.

## Setup

1. Go to [twingate.com](https://www.twingate.com) and create an account and network.
2. Create a remote network and resource.
3. Create a Connector and generate its access and refresh tokens.
4. Enter the network name and tokens in the app's Configuration tab, then start the app.
5. Check the app logs and Twingate console for the Connector's status.

The optional DNS server is used to resolve resources. Local connection logging can also be enabled.

For custom startup commands, edit `twingate.sh` in the app's config folder.
