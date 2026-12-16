class RankResultValidationError extends Error {}

function createRankResult(body, uid, createdAt = new Date()) {
  if (typeof uid !== "string" || uid.length === 0) {
    throw new RankResultValidationError("A signed-in user is required.");
  }
  if (body === null || typeof body !== "object" || Array.isArray(body)) {
    throw new RankResultValidationError("A JSON object is required.");
  }

  const displayName =
    typeof body.displayName === "string" ? body.displayName.trim() : "";
  const subject = typeof body.subject === "string" ? body.subject.trim() : "";
  const { correct, total } = body;

  if (displayName.length === 0 || displayName.length > 100) {
    throw new RankResultValidationError("Display name is invalid.");
  }
  if (subject.length === 0 || subject.length > 100) {
    throw new RankResultValidationError("Subject is invalid.");
  }
  if (
    !Number.isSafeInteger(correct) ||
    !Number.isSafeInteger(total) ||
    total < 1 ||
    total > 1000 ||
    correct < 0 ||
    correct > total
  ) {
    throw new RankResultValidationError("Quiz score is invalid.");
  }

  return {
    uid,
    displayName,
    subject,
    correct,
    total,
    xp: correct * 10,
    createdAt: createdAt.toISOString(),
  };
}

module.exports = { createRankResult, RankResultValidationError };
