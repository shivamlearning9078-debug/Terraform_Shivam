
const express = require("express");
const path = require("path");

const app = express();

const PORT = process.env.PORT || 3000;

// Flask backend URL
const BACKEND_URL =
    process.env.BACKEND_URL || "http://127.0.0.1:5000";

app.use(express.json());
app.use(express.static(path.join(__dirname, "public")));

// Frontend health check
app.get("/health", (req, res) => {
    res.json({
        status: "healthy",
        service: "express-frontend"
    });
});

// Forward form data to Flask backend
app.post("/api/submit", async (req, res) => {
    try {
        const response = await fetch(
            `${BACKEND_URL}/api/submit`,
            {
                method: "POST",
                headers: {
                    "Content-Type": "application/json"
                },
                body: JSON.stringify(req.body)
            }
        );

        const result = await response.json();

        res.status(response.status).json(result);

    } catch (error) {
        console.error("Backend connection error:", error.message);

        res.status(502).json({
            success: false,
            message: "Unable to connect to Flask backend"
        });
    }
});

app.listen(PORT, "0.0.0.0", () => {
    console.log(`Express server running on port ${PORT}`);
    console.log(`Flask backend URL: ${BACKEND_URL}`);
});
