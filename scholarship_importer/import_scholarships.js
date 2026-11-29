const csv = require("csv-parser");
const fs = require("fs");
const path = require("path");
const { initializeApp, cert } = require("firebase-admin/app");
const { getFirestore, FieldValue } = require("firebase-admin/firestore");

// CSV file location: project root

const csvFilePath = path.join(__dirname, "..", "scholarships.csv");

const serviceAccountPath = process.env.GOOGLE_APPLICATION_CREDENTIALS;

if (!serviceAccountPath) {
  console.error("ERROR: GOOGLE_APPLICATION_CREDENTIALS is not set.");
  process.exit(1);
}

if (!fs.existsSync(serviceAccountPath)) {
  console.error("ERROR: Service-account JSON file not found.");
  process.exit(1);
}

if (!fs.existsSync(csvFilePath)) {
  console.error("ERROR: scholarships.csv not found:", csvFilePath);
  process.exit(1);
}

const serviceAccount = require(path.resolve(serviceAccountPath));
initializeApp({ credential: cert(serviceAccount) });
const db = getFirestore();

async function importScholarships() {
  const scholarships = [];
  await new Promise((resolve, reject) => {
    fs.createReadStream(csvFilePath)
      .pipe(csv())
      .on("data", (row) => scholarships.push(row))
      .on("error", reject)
      .on("end", resolve);
  });

  const existing = await db.collection("scholarships").get();
  const idsByName = new Map();
  for (const doc of existing.docs) {
    const name = String(doc.data().name || "").trim().toLowerCase();
    if (name && !idsByName.has(name)) idsByName.set(name, doc.id);
  }

  const batch = db.batch();
  let importedCount = 0;
  for (const row of scholarships) {
    const name = String(row.name || "").trim();
    if (!name) throw new Error("CSV contains a scholarship without a name.");

    const amount = String(row.amount || "").trim() === "" ? null : Number(row.amount);
    if (amount !== null && !Number.isFinite(amount)) {
      throw new Error(`Invalid amount for scholarship: ${name}`);
    }

    const scholarship = {
      name,
      provider: String(row.provider || "").trim(),
      description: String(row.description || "").trim(),
      educationLevel: String(row.educationLevel || "").trim(),
      eligibleClass: String(row.eligibleClass || "").trim(),
      stream: String(row.stream || "All").trim(),
      amount,
      eligibility: String(row.eligibility || "").trim(),
      deadline: String(row.deadline || "").trim(),
      applicationUrl: String(row.applicationUrl || "").trim(),
      isActive: String(row.isActive || "").trim().toLowerCase() === "true",
      verified: false,
      importSource: "scholarships.csv",
      importedAt: FieldValue.serverTimestamp(),
    };
    const documentId =
      idsByName.get(name.toLowerCase()) ||
      `csv_${encodeURIComponent(name.toLowerCase())}`;
    batch.set(db.collection("scholarships").doc(documentId), scholarship, {
      merge: true,
    });
    importedCount++;
  }

  await batch.commit();
  console.log(`Imported ${importedCount} scholarships.`);
}

importScholarships().catch((error) => {
  console.error("Scholarship import failed:", error.message);
  process.exitCode = 1;
});