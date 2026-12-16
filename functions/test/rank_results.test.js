const assert = require("node:assert/strict");
const test = require("node:test");

const {
  createRankResult,
  RankResultValidationError,
} = require("../rank_results");

test("rank result uses verified uid and a server-provided timestamp", () => {
  const createdAt = new Date("2026-12-16T18:00:00.000Z");
  const result = createRankResult(
    {
      uid: "untrusted-uid",
      displayName: " Student ",
      subject: " Math ",
      correct: 3,
      total: 5,
    },
    "verified-uid",
    createdAt,
  );

  assert.deepEqual(result, {
    uid: "verified-uid",
    displayName: "Student",
    subject: "Math",
    correct: 3,
    total: 5,
    xp: 30,
    createdAt: "2026-12-16T18:00:00.000Z",
  });
});

test("rank result rejects invalid score ranges and empty subjects", () => {
  assert.throws(
    () =>
      createRankResult(
        { displayName: "Student", subject: "Math", correct: 6, total: 5 },
        "verified-uid",
      ),
    RankResultValidationError,
  );
  assert.throws(
    () =>
      createRankResult(
        { displayName: "Student", subject: " ", correct: 0, total: 5 },
        "verified-uid",
      ),
    RankResultValidationError,
  );
});
