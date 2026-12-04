const $=s=>document.querySelector(s);
$('#year').textContent=new Date().getFullYear();
const select=$('#seatSelect');for(let i=1;i<=80;i++){const o=document.createElement('option');o.value=i;o.textContent='Seat '+String(i).padStart(2,'0');select.append(o)}
$('#menuBtn').addEventListener('click',()=>$('#nav').classList.toggle('show'));
$('#nav').querySelectorAll('a').forEach(a=>a.addEventListener('click',()=>$('#nav').classList.remove('show')));
const readBookings=()=>JSON.parse(localStorage.getItem('jsdl_bookings')||'[]');
$('#bookingForm').addEventListener('submit',e=>{e.preventDefault();const d=Object.fromEntries(new FormData(e.target));const list=readBookings();list.push({...d,createdAt:new Date().toISOString(),status:'REQUESTED'});localStorage.setItem('jsdl_bookings',JSON.stringify(list));$('#bookingMsg').textContent='Preview request saved on this device. This is not a confirmed reservation.';e.target.reset()});
const dialog=$('#authDialog');$('#loginOpen').addEventListener('click',()=>dialog.showModal());$('#authInfo').addEventListener('click',()=>$('#authMsg').textContent='Connect Supabase Auth to enable secure student and admin accounts.');
$('#sampleQuiz').addEventListener('click',()=>{$('#quizMsg').textContent='Sample: Which planet is known as the Red Planet? Answer: Mars.'});
const search=$('#resourceSearch'),category=$('#resourceCategory');function filterResources(){const q=search.value.toLowerCase(),c=category.value;document.querySelectorAll('.resource').forEach(card=>{const ok=card.textContent.toLowerCase().includes(q)&&(c==='all'||card.textContent.includes(c));card.style.display=ok?'':'none'})}search.addEventListener('input',filterResources);category.addEventListener('change',filterResources);