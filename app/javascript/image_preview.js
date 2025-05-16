document.addEventListener("turbo:load", () => {
  const input = document.getElementById("imageInput");
  const preview = document.getElementById("previewImage");
  console.log("image preview JS loaded");
  if (input && preview) {
    input.addEventListener("change", () => {
      const file = input.files[0];
      if (file) {
        const reader = new FileReader();
        reader.onload = (e) => {
          preview.src = e.target.result;
        };
        reader.readAsDataURL(file);
      }
    });
  }
});