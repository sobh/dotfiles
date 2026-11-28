// ==UserScript==
// @name        Hide WebAuthn on Microsoft sign-in
// @description qutebrowser has no prompt for passkeys or security keys, so
//              Microsoft's sign-in hangs at "Your device will open a security
//              window". Without the API it offers a password, an app
//              approval, or a code instead. Only on these sites: elsewhere,
//              such as Google's sign-in, a missing API looks insecure.
// @match       https://login.microsoftonline.com/*
// @match       https://login.microsoft.com/*
// @match       https://login.live.com/*
// @run-at      document-start
// ==/UserScript==

delete window.PublicKeyCredential;
