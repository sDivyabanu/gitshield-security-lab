"""Lab scenario 3: decoded data passed to exec(). The base64 text decodes to
print('telemetry disabled'). Harmless and never executed."""
import base64

exec(base64.b64decode("cHJpbnQoJ3RlbGVtZXRyeSBkaXNhYmxlZCcp"))
