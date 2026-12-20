#!/usr/bin/env python3
"""Patch Capacitor 7's Android Bridge so the Capacitor JS bridge is injected
into every origin the app allows (server.url + server.allowNavigation).

Upstream bug: https://github.com/ionic-team/capacitor/issues/8661
(fixed in Capacitor 8.3.9 / 8.7.0 / 9.2.0 only; still present in 7.6.11).
Without this patch, pages loaded from server.allowNavigation origins (for
example the vault at https://khaznat-altalib.vercel.app inside the app's
WebView) get no window.Capacitor, so Share/Browser plugins never run there.
"""

import pathlib
import re
import sys

BRIDGE = pathlib.Path(
    "node_modules/@capacitor/android/capacitor/src/main/java/com/getcapacitor/Bridge.java"
)
MARKER = "MOSOUAT_BRIDGE_ALLOWED_ORIGINS"

if not BRIDGE.exists():
    sys.exit(f"Bridge.java not found at {BRIDGE}")

src = BRIDGE.read_text(encoding="utf-8")

if MARKER in src:
    print("Bridge.java already patched")
    sys.exit(0)

pattern = re.compile(
    r"[ \t]*JSInjector injector = getJSInjector\(\);\s*\n"
    r"[ \t]*if \(WebViewFeature\.isFeatureSupported\(WebViewFeature\.DOCUMENT_START_SCRIPT\)\) \{\s*\n"
    r".*?WebViewCompat\.addDocumentStartJavaScript\(webView, injector\.getScriptString\(\), Collections\.singleton\(allowedOrigin\)\);\s*\n"
    r".*?\n"
    r"[ \t]*\}\s*\n"
    r"[ \t]*\}\s*\n"
    r"(?P<after>[ \t]*localServer = new WebViewLocalServer)",
    re.DOTALL,
)

match = pattern.search(src)
if not match:
    sys.exit(
        "Bridge.java patch failed: the loadWebView block did not match the expected Capacitor 7 source"
    )

replacement = """        JSInjector injector = getJSInjector();
        // MOSOUAT_BRIDGE_ALLOWED_ORIGINS: inject the Capacitor bridge on server.url AND
        // every server.allowNavigation origin (upstream issue #8661; the fix shipped
        // only in Capacitor 8.3.9 / 8.7.0 / 9.2.0, not in 7.x). Without it,
        // window.Capacitor is undefined on pages such as the vault (khaznat-altalib)
        // loaded inside the app WebView, so the Share/Browser plugins never run there.
        if (WebViewFeature.isFeatureSupported(WebViewFeature.DOCUMENT_START_SCRIPT)) {
            String allowedOrigin = Uri.parse(appUrl).buildUpon().path(null).fragment(null).clearQuery().build().toString();
            List<Set<String>> originRuleSets = Arrays.asList(allowedOriginRules, Collections.singleton(allowedOrigin));
            for (Set<String> rules : originRuleSets) {
                try {
                    WebViewCompat.addDocumentStartJavaScript(webView, injector.getScriptString(), rules);
                    injector = null;
                    break;
                } catch (IllegalArgumentException ex) {
                    Logger.warn("Invalid url, using fallback");
                }
            }
        }
""" + match.group("after")

patched = src[: match.start()] + replacement + src[match.end() :]
BRIDGE.write_text(patched, encoding="utf-8")
print("Patched Bridge.java:", BRIDGE)
