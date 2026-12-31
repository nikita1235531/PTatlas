// Original landscape miniatures. The picker overlays its existing in-game field icon.
const fields = [
  ["Dandelion Field","4E9BD7","A5D77B","287A4F","FFFDEC"],
  ["Sunflower Field","258EC6","F6E199","578437","FFC229"],
  ["Mushroom Field","6563A6","F7B99B","884346","FF6353"],
  ["Clover Field","3AADC6","CDFDD2","198461","77E889"],
  ["Blue Flower Field","536CB8","9EEAFF","1E5593","58B8FF"],
  ["Bamboo Field","369FAB","D4F5BE","18776E","B3EB6A"],
  ["Spider Field","443955","B5ABDF","353456","D1CDFC"],
  ["Strawberry Field","E9678A","FFE197","A72B46","FF5659"],
  ["Pineapple Patch","4DA8C4","FFE9AA","AD8034","FFD141"],
  ["Stump Field","7377AF","CCA8CA","4F3B59","DB8F63"],
  ["Cactus Field","E07572","FFDE89","AF543F","54C593"],
  ["Pumpkin Patch","714F95","FFBA73","7C413B","FF8C26"],
  ["Pine Tree Forest","29679E","80E7D2","115358","47B88A"],
  ["Rose Field","A14182","FFBDA5","781F45","FF5477"],
  ["Mountain Top Field","3962BA","BDE6FF","283777","A1D4FF"],
  ["Coconut Field","188ABE","73F1FF","1496A9","FFD892"],
  ["Pepper Patch","632984","FF855C","8D2634","FF3D28"]
];
const path=(d,c)=>'<path d="'+d+'" fill="#'+c+'"/>';
const dot=(x,y,r,c)=>'<circle cx="'+x+'" cy="'+y+'" r="'+r+'" fill="#'+c+'"/>';
function feature(i,c) {
  switch(i) {
    case 2: return path("M-3 0L-2-9H2L3 0Z","FFF0CE")+path("M-11-8Q0-32 11-8Q0-5-11-8",c)+dot(-3,-13,2,"FFF4DD")+dot(4,-11,1.8,"FFF4DD");
    case 3: return path("M0 0L-1-10H1Z","C3F581")+[[-4,-11],[4,-11],[0,-16],[0,-7]].map(([x,y])=>dot(x,y,4.7,c)).join("");
    case 5: return path("M-2 0V-30H1V0ZM0-15Q3-23 11-23Q9-16 0-15M0-9Q-6-16-10-14Q-9-9 0-9",c);
    case 6: return '<path d="M0 0V-29M-14-14H14M-11-25L11-3M-11-3L11-25M0-25L9-22 11-14 8-7 0-3-8-7-11-14-9-22ZM0-20L6-18 6-12 0-8-6-12-6-18Z" stroke="#DACFF8" fill="none"/>';
    case 7: return path("M0 0Q-16-19 0-16Q16-19 0 0",c)+path("M0-13L-7-18H-2L0-21 2-18H7Z","8AE075")+dot(-3,-10,1,"FFE895")+dot(2,-7,1,"FFE895");
    case 8: return path("M0-9L-8-24-2-20 0-29 3-20 8-24Z","77D36A")+path("M-6-2V-12Q0-20 6-12V-2Q0 1-6-2",c);
    case 9: return path("M-10 0L-7-18H8L10 0Z","8C4F43")+'<ellipse cy="-18" rx="8" ry="3" fill="#F6BB87"/><ellipse cy="-18" rx="5" ry="1.5" fill="#AD6954"/>';
    case 10: return '<path d="M0 0V-23M0-8H-7V-16M0-12H7V-20" stroke="#54DB98" stroke-width="5" fill="none" stroke-linecap="round"/>';
    case 11: return path("M-1-9L-3-20H1V-9","6DC988")+dot(-4,-7,6,"DC5825")+dot(4,-7,6,"DC5825")+dot(0,-7,7,c);
    case 12: return path("M-2 0V-12H2V0","674643")+path("M0-31L-8-18H-5L-11-9H-6L-13-3H13L6-9H11L5-18H8Z",c)+path("M0-31L-8-18H-5L-11-9H-6L-13-3H0Z","207860");
    case 14: return path("M-22 0L0-30 22 0Z","516EB8")+path("M0-30L-11-15-3-19 2-14 5-19 12-14Z","F6FBFF");
    case 15: return path("M-4 0L0-23H3L0 0Z","B66941")+path("M1-22Q-7-33-15-22L0-21Q-13-20-10-12L2-20Q11-11 13-14L4-22 17-21Q12-31 1-22","3DAB6B")+dot(3,-19,3,"743625");
    case 16: return path("M0-18Q12-17 1-5L-10 0Q-2-6-4-13Z",c)+path("M0-15L-3-20H1L3-24 5-18 7-16Z","7DE76A");
    default: return path("M0 0L-2-14H1V0Z","6FD580")+Array.from({length:8},(_,k)=>dot(5*Math.cos(k*.785),5*Math.sin(k*.785)-15,3.8,c)).join("")+dot(0,-15,3.8,i===1?"693021":"FFE77D");
  }
}
function draw([name,sky,light,base,accent],i) {
  const x=i%4*64,y=Math.floor(i/4)*36;
  let s='<svg x="'+x+'" y="'+y+'" width="64" height="36" overflow="hidden"><defs><linearGradient id="sky'+i+'" x2="0" y2="1"><stop stop-color="#'+sky+'"/><stop offset="1" stop-color="#'+light+'"/></linearGradient></defs><rect width="64" height="36" fill="url(#sky'+i+')"/>';
  s+=dot(12+i%4*9,8,5.1,"FFF0CA")+'<g opacity=".35">'+path("M0 23L14 12 23 19 40 9 64 22V36H0Z",base)+'</g>';
  s+=path("M0 21Q18 14 35 21T64 18V36H0Z",base);
  s+='<g opacity=".32">'+path("M0 28Q24 35 64 22V36H0Z","08092D")+'</g>';
  for (const [j,[cx,cy,k]] of [[6,25,.46],[40,24,.57],[24,32,.92],[53,34,.72]].entries())
    s+='<g transform="translate('+cx+' '+cy+') scale('+k+')">'+feature(i,accent)+'</g>';
  for(let n=0;n<16;n++) s+=dot((n*17)%64,25+n*7%11,.78,n%2?light:accent);
  return s+'</svg>';
}
module.exports = {
  source:'<svg xmlns="http://www.w3.org/2000/svg" width="256" height="180">'+fields.map(draw).join("")+'</svg>',
  names:fields.map(f=>f[0])
};
