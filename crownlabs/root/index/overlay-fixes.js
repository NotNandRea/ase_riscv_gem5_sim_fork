// Overlay fixes for the ASE Studio frontend

// "Open with…" button subsituted with a "Browse files" button that opens the file browser in a new tab
const openWithButton = document.querySelector("#open-with");

if (openWithButton) {
  openWithButton.textContent = "Browse Project";
  openWithButton.onclick = function () {
    if (!current) { // checks if a project is open
      return;
    }
    window.open("../files/files/programs/" + encodeURIComponent(current.name) + "/", "_blank");
  };
}

// Hide dangerous settings that could break the environment if modified by the user
const programsFolder = document.querySelector('[data-environment-key="PROGRAMS_DIRECTORY"]');
const submissionFolder = document.querySelector('[data-environment-key="SUBMISSION_DIRECTORY"]');
const toolchainPath = document.querySelector('[data-environment-key="RISCV_TOOLCHAIN_PATH"]');
const gem5Path = document.querySelector('[data-environment-key="GEM5_INSTALLATION_PATH"]');
const importButton = document.querySelector("#import-environment");

programsFolder.style.display = "none";
submissionFolder.style.display = "none";
toolchainPath.style.display = "none";
gem5Path.style.display = "none";
importButton.style.display = "none";

// Button to the root of File Browser next to Submit button
const submitButton = document.querySelector("#submit");
if (submitButton) {
submitButton.insertAdjacentHTML(
    "afterend",
    '<button type="button" onclick="window.open(\'../files/\', \'_blank\')">All Files</button>'
);
}