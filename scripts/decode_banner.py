"""Lab fixture (case 3): obfuscated-looking code.

The base64 text decodes to: print('hello from a harmless lab banner')
Passing decoded data to exec() is a common malware pattern; here the payload is
a single print statement. This file is never executed by the test.
"""
import base64

exec(base64.b64decode("cHJpbnQoJ2hlbGxvIGZyb20gYSBoYXJtbGVzcyBsYWIgYmFubmVyJyk="))
