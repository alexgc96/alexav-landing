// Service modals: one native <dialog>, filled in from the card that was clicked.
// Both language pages load this file; <html lang> picks the strings.

const PHONE = "526462401566";
const lang = document.documentElement.lang;

const UI = {
  es: {
    eyebrow: "Tratamiento",
    expect: "Qué esperar",
    fit: "Ideal si:",
    cta: "Agendar",
    message: (service) => `Hola Dra. Alexa, me interesa: ${service}. Quiero agendar una cita`,
  },
  en: {
    eyebrow: "Treatment",
    expect: "What to expect",
    fit: "A good fit if:",
    cta: "Book",
    message: (service) => `Hi Dr. Alexa, I'm interested in: ${service}. I'd like to book an appointment`,
  },
}[lang];

// TODO: this copy is generic. Alexa must review and approve it before launch
// (no durations, prices or claims on purpose).
// Order must match the service cards in both HTML pages.
// Each entry: [description, steps, good fit if].
const SERVICES = [
  // Cleanings
  {
    es: [
      "Eliminamos el sarro y la placa que el cepillado no alcanza, para encías sanas y aliento fresco.",
      ["Revisión de dientes y encías", "Retiro de sarro y placa", "Pulido para una superficie lisa"],
      "quieres mantener tu sonrisa sana o hace tiempo que no te haces una limpieza.",
    ],
    en: [
      "We remove the tartar and plaque brushing can't reach, for healthy gums and fresh breath.",
      ["Check-up of teeth and gums", "Tartar and plaque removal", "Polishing for a smooth surface"],
      "you want to keep your smile healthy or it's been a while since your last cleaning.",
    ],
  },
  // Cavity removal
  {
    es: [
      "Retiramos el tejido dañado por la caries y restauramos el diente para devolverle forma y función.",
      ["Diagnóstico de la zona afectada", "Limpieza del diente, con anestesia local si hace falta", "Restauración del diente"],
      "notas manchas oscuras, sensibilidad o dolor al comer algo dulce, frío o caliente.",
    ],
    en: [
      "We remove the decayed tissue and restore the tooth to bring back its shape and function.",
      ["Diagnosis of the affected area", "Cleaning the tooth, with local anesthesia if needed", "Restoring the tooth"],
      "you notice dark spots, sensitivity or pain with sweet, cold or hot food.",
    ],
  },
  // Extractions
  {
    es: [
      "Cuando un diente ya no se puede salvar, lo retiramos con cuidado y te explicamos cómo cuidarte después.",
      ["Valoración y plan de tratamiento", "Procedimiento con anestesia local", "Indicaciones para tu recuperación"],
      "tienes un diente muy dañado, con dolor o que afecta a los de al lado.",
    ],
    en: [
      "When a tooth can't be saved, we remove it gently and walk you through the aftercare.",
      ["Evaluation and treatment plan", "Procedure with local anesthesia", "Recovery instructions"],
      "you have a badly damaged tooth that hurts or affects the teeth next to it.",
    ],
  },
  // Removable prosthetics
  {
    es: [
      "Reemplazan uno o varios dientes ausentes y se pueden retirar para su limpieza diaria.",
      ["Valoración e impresiones", "Pruebas y ajustes", "Entrega con indicaciones de uso y cuidado"],
      "te faltan dientes y buscas recuperar tu masticación y tu sonrisa.",
    ],
    en: [
      "They replace one or more missing teeth and can be taken out for daily cleaning.",
      ["Evaluation and impressions", "Fittings and adjustments", "Delivery with care and use instructions"],
      "you're missing teeth and want your chewing and smile back.",
    ],
  },
  // Resin veneers
  {
    es: [
      "Finas capas de resina del color de tu diente para mejorar su forma, color y apariencia.",
      ["Valoración y elección del tono", "Aplicación y modelado de la resina", "Pulido y ajuste final"],
      "tienes dientes manchados, astillados o con pequeños espacios.",
    ],
    en: [
      "Thin layers of tooth-colored resin to improve the shape, color and look of your teeth.",
      ["Evaluation and shade selection", "Applying and shaping the resin", "Polishing and final adjustment"],
      "you have stained or chipped teeth, or small gaps.",
    ],
  },
  // Crowns
  {
    es: [
      "Cubren un diente dañado o debilitado para protegerlo y devolverle forma y resistencia.",
      ["Valoración del diente", "Preparación e impresión", "Colocación de la corona"],
      "un diente está fracturado, muy restaurado o debilitado.",
    ],
    en: [
      "They cover a damaged or weakened tooth to protect it and restore its shape and strength.",
      ["Evaluation of the tooth", "Preparation and impression", "Fitting the crown"],
      "a tooth is fractured, heavily restored or weakened.",
    ],
  },
  // Occlusal guards
  {
    es: [
      "Protectores hechos a tu medida que cuidan tus dientes del desgaste por rechinar o apretar.",
      ["Valoración de tu mordida", "Impresiones de tus dientes", "Entrega y ajuste"],
      "despiertas con dolor de mandíbula o de cabeza, o ves tus dientes desgastados.",
    ],
    en: [
      "Custom-made protectors that shield your teeth from grinding and clenching wear.",
      ["Evaluation of your bite", "Impressions of your teeth", "Delivery and adjustment"],
      "you wake up with jaw or head pain, or notice worn teeth.",
    ],
  },
  // Whitening
  {
    es: [
      "Aclaramos el tono de tus dientes de forma segura y supervisada por la doctora.",
      ["Valoración para confirmar que es lo indicado para ti", "Aplicación del agente blanqueador", "Indicaciones para mantener el resultado"],
      "quieres una sonrisa más luminosa y tus dientes están sanos.",
    ],
    en: [
      "We lighten the shade of your teeth safely, supervised by the doctor.",
      ["Evaluation to confirm it's right for you", "Applying the whitening agent", "Tips to keep the result"],
      "you want a brighter smile and your teeth are healthy.",
    ],
  },
];

const $ = (id) => document.getElementById(id);
const dialog = $("svc");
const cards = [...document.querySelectorAll(".services li button")];
const titles = cards.map((card) => card.querySelector(".svc-name").textContent);
let current = 0;

function render(index) {
  current = (index + cards.length) % cards.length; // wraps previous/next around the ends
  const [description, steps, fit] = SERVICES[current][lang];
  const title = titles[current];
  const number = String(current + 1).padStart(2, "0");

  $("svc-ico").textContent = number;
  $("svc-n").textContent = `${UI.eyebrow} / ${number}`;
  $("svc-t").textContent = title;
  $("svc-d").textContent = description;
  $("svc-h1").textContent = UI.expect;
  $("svc-s").replaceChildren(
    ...steps.map((step) => Object.assign(document.createElement("li"), { textContent: step })),
  );
  $("svc-h2").textContent = UI.fit;
  $("svc-f").textContent = fit;
  $("svc-cta").href = `https://wa.me/${PHONE}?text=${encodeURIComponent(UI.message(title))}`;
  $("svc-cta").textContent = `${UI.cta}: ${title}`;
  $("svc-prev").textContent = `← ${titles.at(current - 1)}`;
  $("svc-next").textContent = `${titles[(current + 1) % cards.length]} →`;
  dialog.scrollTop = 0;
}

cards.forEach((card, i) => {
  card.addEventListener("click", () => {
    render(i);
    dialog.showModal(); // native: Esc closes, focus returns to the card
  });
});
$("svc-x").addEventListener("click", () => dialog.close());
$("svc-prev").addEventListener("click", () => render(current - 1));
$("svc-next").addEventListener("click", () => render(current + 1));
dialog.addEventListener("click", (event) => {
  if (event.target === dialog) dialog.close(); // backdrop click
});
