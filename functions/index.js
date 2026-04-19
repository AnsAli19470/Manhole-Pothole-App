const functions = require("firebase-functions");
const admin = require("firebase-admin");
const crypto = require("crypto");

admin.initializeApp();

const db = admin.firestore();

function getPepper() {
  return process.env.OTP_PEPPER || (functions.config().otp && functions.config().otp.pepper) || "dev-only-change-in-production";
}

function hashCode(code) {
  return crypto.createHash("sha256").update(`${getPepper()}:${code}`).digest("hex");
}

/**
 * Callable (authenticated). Generates 4-digit OTP, stores hash, emails user via Resend if RESEND_API_KEY is set.
 */
exports.sendEmailVerificationOtp = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError("unauthenticated", "Sign in required");
  }
  const uid = context.auth.uid;
  const email = context.auth.token.email;
  if (!email) {
    throw new functions.https.HttpsError("failed-precondition", "No email on account");
  }

  const code = String(Math.floor(Math.random() * 10000)).padStart(4, "0");
  const hash = hashCode(code);

  await db.collection("emailOtpCodes").doc(uid).set({
    hash,
    expiresAt: admin.firestore.Timestamp.fromMillis(Date.now() + 15 * 60 * 1000),
    attempts: 0,
  });

  const resendKey = process.env.RESEND_API_KEY;
  if (resendKey) {
    const from = process.env.RESEND_FROM || "Amaar <onboarding@resend.dev>";
    const res = await fetch("https://api.resend.com/emails", {
      method: "POST",
      headers: {
        Authorization: `Bearer ${resendKey}`,
        "Content-Type": "application/json",
      },
      body: JSON.stringify({
        from,
        to: [email],
        subject: "Your Amaar verification code",
        html: `<p>Your verification code is:</p><p style="font-size:28px;font-weight:bold;letter-spacing:4px">${code}</p><p>This code expires in 15 minutes.</p>`,
      }),
    });
    if (!res.ok) {
      const t = await res.text();
      console.error("Resend error", res.status, t);
      throw new functions.https.HttpsError("internal", "Could not send email");
    }
  } else {
    console.warn(`[email OTP] RESEND_API_KEY not set — code for ${email}: ${code}`);
  }

  return { ok: true };
});

/**
 * Callable (authenticated). Verifies 4-digit code and sets users/{uid}.emailVerifiedByOtp = true
 */
exports.verifyEmailOtp = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError("unauthenticated", "Sign in required");
  }
  const uid = context.auth.uid;
  const raw = data && data.code != null ? String(data.code) : "";
  const code = raw.replace(/\D/g, "");
  if (code.length !== 4) {
    throw new functions.https.HttpsError("invalid-argument", "Enter the 4-digit code");
  }

  const ref = db.collection("emailOtpCodes").doc(uid);
  const snap = await ref.get();
  if (!snap.exists) {
    throw new functions.https.HttpsError("failed-precondition", "No code sent. Tap Resend code.");
  }

  const d = snap.data();
  const expiresAt = d.expiresAt.toMillis();
  if (Date.now() > expiresAt) {
    await ref.delete();
    throw new functions.https.HttpsError("deadline-exceeded", "Code expired. Request a new one.");
  }

  const attempts = d.attempts || 0;
  if (attempts >= 5) {
    throw new functions.https.HttpsError("resource-exhausted", "Too many attempts. Request a new code.");
  }

  if (hashCode(code) !== d.hash) {
    await ref.update({ attempts: attempts + 1 });
    throw new functions.https.HttpsError("permission-denied", "Wrong code");
  }

  await ref.delete();
  await db.collection("users").doc(uid).update({ emailVerifiedByOtp: true });
  return { ok: true };
});
