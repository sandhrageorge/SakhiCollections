// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails"
import "controllers"

import "trix"
import "@rails/actiontext"
import "./image_preview"
import $ from "jquery"





// document.addEventListener("DOMContentLoaded", function () {
//   const fileInput = document.getElementById("fileInput");
//   const importBtn = document.getElementById("importBtn");

//   fileInput.addEventListener("change", function () {
//     if (fileInput.files.length > 0) {
//       importBtn.disabled = false;
//     } else {
//       importBtn.disabled = true;
//     }
//   });
// });

// document.addEventListener("turbo:load", function () {
//   const input = document.getElementById("imageInput");
//   const preview = document.getElementById("previewImage");
 
//   if (input && preview) {
//     input.addEventListener("change", function () {
//       const file = input.files[0];
//       if (file) {
//         const reader = new FileReader();
//         reader.onload = function (e) {
//           preview.src = e.target.result;
//         };
//         reader.readAsDataURL(file);
//       }
//     });
//   }
// });

$(document).ready(function(){
  // console.log("hii");
  $("#datepicker").datepicker();
});
