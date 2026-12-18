'use strict';
const visits = document.querySelector('#views');
if (navigator.doNotTrack === '1' || navigator.globalPrivacyControl) {
  visits.textContent = 'Counter disabled by your privacy preference';
} else {
  const badge = new Image();
  badge.alt = 'Page counter unavailable';
  badge.referrerPolicy = 'no-referrer';
  badge.src = 'https://hits.sh/ibads17.github.io/OpenCoreLab.svg?view=today-total&label=Page%20views';
  visits.replaceChildren(badge);
}
async function downloads() {
  const target = document.querySelector('#downloads');
  try {
    const response = await fetch('https://api.github.com/repos/IbadS17/OpenCoreLab/releases?per_page=100', {credentials:'omit',referrerPolicy:'no-referrer'});
    if (!response.ok) throw Error();
    const releases = await response.json();
    const assets = releases.flatMap(r => r.assets).filter(a => /^OpenCoreLab-Victus-.*\.zip$/i.test(a.name));
    if (!assets.length) throw Error();
    const count = assets.reduce((sum,a)=>sum + a.download_count,0);
    target.textContent = count.toLocaleString() + ' ZIP downloads';
    document.querySelector('#versions').textContent = assets.map(a=>a.name.replace('OpenCoreLab-Victus-','v').replace('.zip','')+' · '+a.download_count.toLocaleString()).join('   /   ');
  } catch {
    target.textContent = 'Download totals unavailable';
  }
}
downloads();
