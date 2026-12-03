// 单词卡 离线缓存
const CACHE = 'dancika-7f9098a2';
const ASSETS = ["./", "index.html", "words.js", "manifest.webmanifest", "icon-192.png", "icon-512.png", "apple-touch-icon.png", "Resources/audio/abandon.mp3", "Resources/audio/ability.mp3", "Resources/audio/absorb.mp3", "Resources/audio/accurate.mp3", "Resources/audio/achieve.mp3", "Resources/audio/adapt.mp3", "Resources/audio/additional.mp3", "Resources/audio/admire.mp3", "Resources/audio/advantage.mp3", "Resources/audio/afford.mp3", "Resources/audio/ancient.mp3", "Resources/audio/anxious.mp3", "Resources/audio/apologize.mp3", "Resources/audio/appoint.mp3", "Resources/audio/appointment.mp3", "Resources/audio/appreciate.mp3", "Resources/audio/approach.mp3", "Resources/audio/architectural_rank.mp3", "Resources/audio/argue.mp3", "Resources/audio/arrange.mp3", "Resources/audio/arrow.mp3", "Resources/audio/assign.mp3", "Resources/audio/assume.mp3", "Resources/audio/attach.mp3", "Resources/audio/attack.mp3", "Resources/audio/attempt.mp3", "Resources/audio/attitude.mp3", "Resources/audio/available.mp3", "Resources/audio/avoid.mp3", "Resources/audio/balance.mp3", "Resources/audio/ban_the_opium_trade.mp3", "Resources/audio/bangyan.mp3", "Resources/audio/bare_one_s_teeth.mp3", "Resources/audio/behavior.mp3", "Resources/audio/believe.mp3", "Resources/audio/benefit.mp3", "Resources/audio/bookshelf.mp3", "Resources/audio/borrow.mp3", "Resources/audio/boundary.mp3", "Resources/audio/brick.mp3", "Resources/audio/bridal_chamber.mp3", "Resources/audio/brief.mp3", "Resources/audio/broad.mp3", "Resources/audio/bronze_lion.mp3", "Resources/audio/budget.mp3", "Resources/audio/candidate.mp3", "Resources/audio/carve.mp3", "Resources/audio/central_axis.mp3", "Resources/audio/ceremonial_robe.mp3", "Resources/audio/ceremony.mp3", "Resources/audio/characteristic.mp3", "Resources/audio/charm.mp3", "Resources/audio/civil_and_military_officials.mp3", "Resources/audio/civil_service_examination.mp3", "Resources/audio/classical_text.mp3", "Resources/audio/claw.mp3", "Resources/audio/clay.mp3", "Resources/audio/coffered_ceiling.mp3", "Resources/audio/coffin.mp3", "Resources/audio/coiling_dragon.mp3", "Resources/audio/column.mp3", "Resources/audio/come_to_nothing.mp3", "Resources/audio/commoner.mp3", "Resources/audio/compare.mp3", "Resources/audio/conduct_state_affairs.mp3", "Resources/audio/consort.mp3", "Resources/audio/continuation.mp3", "Resources/audio/convey.mp3", "Resources/audio/cooperation.mp3", "Resources/audio/correspond_to.mp3", "Resources/audio/corridor.mp3", "Resources/audio/court.mp3", "Resources/audio/craftsman.mp3", "Resources/audio/crane.mp3", "Resources/audio/crown_prince.mp3", "Resources/audio/cub.mp3", "Resources/audio/curve_around.mp3", "Resources/audio/cypress.mp3", "Resources/audio/daoguang.mp3", "Resources/audio/decorative.mp3", "Resources/audio/decorative_animal_figures.mp3", "Resources/audio/deity.mp3", "Resources/audio/detour.mp3", "Resources/audio/devotion.mp3", "Resources/audio/dignity.mp3", "Resources/audio/distinction.mp3", "Resources/audio/distinctive.mp3", "Resources/audio/double_eaved_hip_and_gable_roof.mp3", "Resources/audio/dragon.mp3", "Resources/audio/drainage.mp3", "Resources/audio/dynasty.mp3", "Resources/audio/east_glorious_gate.mp3", "Resources/audio/edict.mp3", "Resources/audio/eight_trigrams_movement.mp3", "Resources/audio/elegant.mp3", "Resources/audio/embody.mp3", "Resources/audio/embroidered_ball.mp3", "Resources/audio/empress.mp3", "Resources/audio/empress_dowager_cixi.mp3", "Resources/audio/entertain.mp3", "Resources/audio/enthronement.mp3", "Resources/audio/envoy.mp3", "Resources/audio/equivalent_to.mp3", "Resources/audio/exquisite.mp3", "Resources/audio/favourable_weather.mp3", "Resources/audio/fire_prevention.mp3", "Resources/audio/floor_area.mp3", "Resources/audio/flowing_water.mp3", "Resources/audio/fortune.mp3", "Resources/audio/gate_of_heavenly_purity.mp3", "Resources/audio/gate_of_supreme_harmony.mp3", "Resources/audio/gentle.mp3", "Resources/audio/gilded.mp3", "Resources/audio/glazed_tile.mp3", "Resources/audio/golden_throne_hall.mp3", "Resources/audio/golden_water_river.mp3", "Resources/audio/govern.mp3", "Resources/audio/grandeur.mp3", "Resources/audio/guangxu.mp3", "Resources/audio/guard.mp3", "Resources/audio/guardian_deity.mp3", "Resources/audio/hall_of_central_harmony.mp3", "Resources/audio/hall_of_imperial_peace.mp3", "Resources/audio/hall_of_mental_cultivation.mp3", "Resources/audio/hall_of_preserving_harmony.mp3", "Resources/audio/hall_of_supreme_harmony.mp3", "Resources/audio/hall_of_union.mp3", "Resources/audio/harmonious_union.mp3", "Resources/audio/hear_reports.mp3", "Resources/audio/heir.mp3", "Resources/audio/heshen.mp3", "Resources/audio/hidden.mp3", "Resources/audio/hierarchy.mp3", "Resources/audio/hip_roof.mp3", "Resources/audio/hold_ceremonies.mp3", "Resources/audio/homage.mp3", "Resources/audio/hundred_days_reform.mp3", "Resources/audio/illustrate.mp3", "Resources/audio/imperial_authority.mp3", "Resources/audio/imperial_banquet.mp3", "Resources/audio/imperial_clan.mp3", "Resources/audio/imperial_garden.mp3", "Resources/audio/imperial_palace.mp3", "Resources/audio/imperial_past.mp3", "Resources/audio/imperial_seal.mp3", "Resources/audio/imperial_wedding.mp3", "Resources/audio/in_depth.mp3", "Resources/audio/incense_burner.mp3", "Resources/audio/inner_court.mp3", "Resources/audio/inner_golden_water_bridges.mp3", "Resources/audio/interior_decoration.mp3", "Resources/audio/interrupt.mp3", "Resources/audio/intertwine.mp3", "Resources/audio/issue_edicts.mp3", "Resources/audio/jade_belt.mp3", "Resources/audio/jewel.mp3", "Resources/audio/jiaqing.mp3", "Resources/audio/jingyun_gate.mp3", "Resources/audio/justice.mp3", "Resources/audio/knead.mp3", "Resources/audio/layout.mp3", "Resources/audio/legitimacy.mp3", "Resources/audio/leisure_activity.mp3", "Resources/audio/limestone.mp3", "Resources/audio/living_quarters.mp3", "Resources/audio/longevity.mp3", "Resources/audio/longzong_gate.mp3", "Resources/audio/lush.mp3", "Resources/audio/magnificent.mp3", "Resources/audio/majesty.mp3", "Resources/audio/marble.mp3", "Resources/audio/matters_of_state.mp3", "Resources/audio/memorial.mp3", "Resources/audio/meridian_gate.mp3", "Resources/audio/metallic.mp3", "Resources/audio/metre.mp3", "Resources/audio/modest.mp3", "Resources/audio/mould.mp3", "Resources/audio/mythical_beast.mp3", "Resources/audio/nickname.mp3", "Resources/audio/nobility.mp3", "Resources/audio/non_action.mp3", "Resources/audio/non_interference.mp3", "Resources/audio/offering_table.mp3", "Resources/audio/official.mp3", "Resources/audio/official_post.mp3", "Resources/audio/ornament.mp3", "Resources/audio/ornate.mp3", "Resources/audio/outer_court.mp3", "Resources/audio/overnight.mp3", "Resources/audio/palace_examination.mp3", "Resources/audio/palace_museum.mp3", "Resources/audio/palace_of_earthly_tranquility.mp3", "Resources/audio/palace_of_heavenly_purity.mp3", "Resources/audio/pass_the_throne.mp3", "Resources/audio/passageway.mp3", "Resources/audio/pavilion.mp3", "Resources/audio/pavilion_of_a_thousand_autumns.mp3", "Resources/audio/pavilion_of_ten_thousand_springs.mp3", "Resources/audio/paw.mp3", "Resources/audio/pay_respects.mp3", "Resources/audio/peace_and_prosperity.mp3", "Resources/audio/pearl.mp3", "Resources/audio/plaque.mp3", "Resources/audio/polish.mp3", "Resources/audio/pose.mp3", "Resources/audio/power_and_authority.mp3", "Resources/audio/pray_for.mp3", "Resources/audio/precious_wood.mp3", "Resources/audio/preside_over.mp3", "Resources/audio/prince.mp3", "Resources/audio/principal.mp3", "Resources/audio/prosperity.mp3", "Resources/audio/pyramid_roof.mp3", "Resources/audio/qianlong.mp3", "Resources/audio/railing.mp3", "Resources/audio/rank.mp3", "Resources/audio/refined.mp3", "Resources/audio/reform.mp3", "Resources/audio/relic.mp3", "Resources/audio/repair.mp3", "Resources/audio/reserved_for.mp3", "Resources/audio/residence.mp3", "Resources/audio/ridge.mp3", "Resources/audio/rite.mp3", "Resources/audio/ritual.mp3", "Resources/audio/rockery.mp3", "Resources/audio/rockery_of_accumulated_beauty.mp3", "Resources/audio/roughly.mp3", "Resources/audio/scratch.mp3", "Resources/audio/secret_designation.mp3", "Resources/audio/self_strengthening_movement.mp3", "Resources/audio/speciality_shop.mp3", "Resources/audio/spirit_tablet.mp3", "Resources/audio/square_metre.mp3", "Resources/audio/statue.mp3", "Resources/audio/status.mp3", "Resources/audio/storey.mp3", "Resources/audio/succession.mp3", "Resources/audio/summit.mp3", "Resources/audio/supervise.mp3", "Resources/audio/supreme_authority.mp3", "Resources/audio/symbolize.mp3", "Resources/audio/symmetrical.mp3", "Resources/audio/tanhua.mp3", "Resources/audio/taoist_temple.mp3", "Resources/audio/tap.mp3", "Resources/audio/temporary_exhibition.mp3", "Resources/audio/the_forbidden_city.mp3", "Resources/audio/throne.mp3", "Resources/audio/title_of_jinshi.mp3", "Resources/audio/tongzhi.mp3", "Resources/audio/tonne.mp3", "Resources/audio/tower.mp3", "Resources/audio/truncated_pyramid_roof.mp3", "Resources/audio/turmoil.mp3", "Resources/audio/unesco_world_heritage_site.mp3", "Resources/audio/unusual_plants.mp3", "Resources/audio/vigorous.mp3", "Resources/audio/visible.mp3", "Resources/audio/ward_off_evil.mp3", "Resources/audio/warm_chamber.mp3", "Resources/audio/winter_solstice.mp3", "Resources/audio/witness_to_history.mp3", "Resources/audio/worship.mp3", "Resources/audio/wrap.mp3", "Resources/audio/xianfeng.mp3", "Resources/audio/xuantong_puyi.mp3", "Resources/audio/yin_and_yang.mp3", "Resources/audio/yongle_reign.mp3", "Resources/audio/zhuangyuan.mp3"];

self.addEventListener('install', e => {
  e.waitUntil((async () => {
    const c = await caches.open(CACHE);
    // 分批放，避免一次性 271 个请求把手机压垮
    for (let i = 0; i < ASSETS.length; i += 20) {
      await Promise.all(ASSETS.slice(i, i + 20).map(u => c.add(u).catch(() => null)));
    }
    self.skipWaiting();
  })());
});

self.addEventListener('activate', e => {
  e.waitUntil((async () => {
    const keys = await caches.keys();
    await Promise.all(keys.filter(k => k !== CACHE).map(k => caches.delete(k)));
    await self.clients.claim();
  })());
});

self.addEventListener('fetch', e => {
  const req = e.request;
  if (req.method !== 'GET') return;
  const url = new URL(req.url);
  if (url.origin !== location.origin) return;
  if (url.pathname.endsWith('.mp3')) {
    e.respondWith((async () => {
      const c = await caches.open(CACHE);
      const hit = await c.match(req);
      if (hit) return hit;
      try {
        const res = await fetch(req);
        if (res.ok) c.put(req, res.clone());
        return res;
      } catch (err) {
        return new Response('', { status: 504 });
      }
    })());
    return;
  }
  e.respondWith((async () => {
    try {
      const res = await fetch(req);
      if (res.ok) {
        const c = await caches.open(CACHE);
        c.put(req, res.clone());
      }
      return res;
    } catch (err) {
      const c = await caches.open(CACHE);
      const hit = await c.match(req);
      if (hit) return hit;
      throw err;
    }
  })());
});
