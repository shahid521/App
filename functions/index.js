const { getAuth } = require("firebase-admin/auth");
const { initializeApp } = require("firebase-admin/app");
const { defineString } = require("firebase-functions/params");
const { onRequest } = require("firebase-functions/v2/https");
const { google } = require("googleapis");

const {
  createRankResult,
  RankResultValidationError,
} = require("./rank_results");

initializeApp();

const driveFolderId = defineString("DRIVE_SHARED_FOLDER_ID", {
  default: "1bV32zZytQd1WKPkjjCrdahhbZB7VkM6n",
});
const auth = new google.auth.GoogleAuth({
  scopes: ["https://www.googleapis.com/auth/drive"],
});
const drive = google.drive({ version: "v3", auth });

function sendError(res, status, message) {
  res.status(status).json({ error: { message } });
}

exports.uploadRankResults = onRequest(
  { region: "us-central1", maxInstances: 2 },
  async (req, res) => {
    if (req.method !== "POST") {
      res.set("Allow", "POST");
      sendError(res, 405, "POST required.");
      return;
    }

    const authorization = req.get("authorization") || "";
    const token = authorization.match(/^Bearer\s+(\S+)$/i)?.[1];
    if (!token) {
      sendError(res, 401, "Firebase authentication required.");
      return;
    }

    let decodedToken;
    try {
      decodedToken = await getAuth().verifyIdToken(token);
    } catch (error) {
      const isAuthError =
        typeof error?.code === "string" && error.code.startsWith("auth/");
      if (!isAuthError) {
        console.error("Firebase ID token verification failed.", error);
      }
      sendError(
        res,
        isAuthError ? 401 : 500,
        isAuthError ? "Invalid Firebase ID token." : "Authentication unavailable.",
      );
      return;
    }

    let rankResult;
    try {
      rankResult = createRankResult(req.body, decodedToken.uid);
    } catch (error) {
      if (!(error instanceof RankResultValidationError)) {
        console.error("Could not validate rank result.", error);
        sendError(res, 500, "Could not validate rank result.");
        return;
      }
      sendError(res, 400, error.message);
      return;
    }

    const folderId = driveFolderId.value();
    if (!folderId) {
      console.error("DRIVE_SHARED_FOLDER_ID is not configured.");
      sendError(res, 503, "Drive upload is not configured.");
      return;
    }

    try {
      const file = await drive.files.create({
        requestBody: {
          name: `rank_results_${decodedToken.uid}_${Date.now()}.json`,
          parents: [folderId],
        },
        media: {
          mimeType: "application/json",
          body: JSON.stringify(rankResult, null, 2),
        },
        fields: "id",
      });

      res.status(200).json({ success: true, fileId: file.data.id });
    } catch (error) {
      console.error("Error writing rank result to Drive.", error);
      sendError(res, 502, "Failed to upload rank result to Drive.");
    }
  },
);
