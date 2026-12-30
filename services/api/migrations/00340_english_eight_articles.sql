-- +goose Up
-- English text for eight pages that showed Persian on the English site (owner OK 2026-12-30): title, summary, keywords and
-- author of six analyses made in the admin, and the two first scrap articles in full. Only empty English fields are filled,
-- so anything staff have written is kept. Rows that do not exist (a fresh database) are untouched. The six analyses' bodies
-- are not translated here.
UPDATE app.articles SET
  title_en = COALESCE(NULLIF(title_en, ''), 'Aluminium technical analysis | Ascending channel and key levels on the daily chart'),
  summary_en = COALESCE(NULLIF(summary_en, ''), 'In this part we look at the daily chart of aluminium against the dollar (ALU/USD). We mark the ascending channel, the trend line and the main support and resistance zones, and show where the price stands within this structure.'),
  keywords_en = COALESCE(NULLIF(keywords_en, ''), 'aluminium technical analysis, aluminium price, global aluminium, ascending channel, trend line, support and resistance'),
  author_en = COALESCE(NULLIF(author_en, ''), 'Alan Felez Analysts'),
  updated_at = now()
WHERE slug = 'aluminum-technical-analysis';

UPDATE app.articles SET
  title_en = COALESCE(NULLIF(title_en, ''), 'How do Federal Reserve and central bank decisions move metal prices?'),
  summary_en = COALESCE(NULLIF(summary_en, ''), 'Central banks'' monetary policy is one of the main factors that set the direction of global commodity markets. Decisions of the US Federal Reserve matter in particular, because a change in US interest rates affects the value of the dollar, the cost of financing and the flow of capital in world markets. This video explains how a rate rise, by strengthening the dollar, makes metals such as aluminium, copper and zinc more expensive for buyers outside the dollar. A rate cut, on the other hand, can support commodity prices by weakening the dollar and easing financial conditions. We also explain that the market reacts not only to the decision itself but also to earlier expectations and the outlook for monetary policy.'),
  keywords_en = COALESCE(NULLIF(keywords_en, ''), 'fundamental analysis, Federal Reserve, monetary policy, US interest rate, dollar value, dollar index'),
  author_en = COALESCE(NULLIF(author_en, ''), 'Alan Felez Analysts'),
  updated_at = now()
WHERE slug = 'central-banks-fed-policy-metals';

UPDATE app.articles SET
  title_en = COALESCE(NULLIF(title_en, ''), 'Copper (XCUUSD) technical analysis with the Ichimoku cloud | The next move of the world price'),
  summary_en = COALESCE(NULLIF(summary_en, ''), 'In this part we look at the world copper price with the Ichimoku indicator. We explain what the Kumo cloud, its change of colour and the position of the price against the cloud say about the trend.'),
  keywords_en = COALESCE(NULLIF(keywords_en, ''), 'copper technical analysis, world copper price, XCUUSD, Ichimoku, Kumo cloud, Ichimoku indicator'),
  author_en = COALESCE(NULLIF(author_en, ''), 'Alan Felez Analysts'),
  updated_at = now()
WHERE slug = 'copper-ichimoku-technical-analysis';

UPDATE app.articles SET
  title_en = COALESCE(NULLIF(title_en, ''), 'How do Treasury yields and real interest rates affect gold and metals?'),
  summary_en = COALESCE(NULLIF(summary_en, ''), 'To understand the metals market it is not enough to watch central bank interest rates. Bond yields and real interest rates need to be followed too. In this video we look at the 10-year US Treasury yield. We explain why a rise in it makes assets that pay no income, such as gold, less attractive, and how the real interest rate comes from the gap between the nominal yield and inflation expectations. We also show the chart of gold against the real interest rate. Finally, we explain why the effect of these variables on industrial metals is more complex and has to be read together with economic growth, the dollar and physical demand.'),
  keywords_en = COALESCE(NULLIF(keywords_en, ''), 'fundamental analysis, Treasury yield, US 10-year Treasury, real interest rate, gold price, gold and interest rates'),
  author_en = COALESCE(NULLIF(author_en, ''), 'Alan Felez Analysts'),
  updated_at = now()
WHERE slug = 'treasury-yields-real-rates-gold';

UPDATE app.articles SET
  title_en = COALESCE(NULLIF(title_en, ''), 'How do US inflation and jobs data affect the metals market? | CPI, NFP and Fed policy'),
  summary_en = COALESCE(NULLIF(summary_en, ''), 'US inflation and employment figures are among the most important data that change market expectations. In this video we look at two indicators, CPI (consumer inflation) and NFP (non-farm payrolls). We explain why inflation or employment that is stronger than expected can raise the chance that the Federal Reserve keeps a tight policy. In contrast, falling inflation and a weaker labour market open the way for rate cuts. Finally, we explain why, for a careful reading of the metals market, these data should be seen together and alongside the outlook for economic growth.'),
  keywords_en = COALESCE(NULLIF(keywords_en, ''), 'fundamental analysis, US inflation, CPI, consumer price index, US employment data, NFP'),
  author_en = COALESCE(NULLIF(author_en, ''), 'Alan Felez Analysts'),
  updated_at = now()
WHERE slug = 'us-inflation-jobs-fed-metals';

UPDATE app.articles SET
  title_en = COALESCE(NULLIF(title_en, ''), 'Zinc technical analysis | Long-term trend line and the sensitive price area'),
  summary_en = COALESCE(NULLIF(summary_en, ''), 'In this part we look at the zinc futures chart. We show the long-term trend line, the structure of the recent price move and the area the market is in on the chart, and go through the possible scenarios ahead.'),
  keywords_en = COALESCE(NULLIF(keywords_en, ''), 'zinc technical analysis, zinc price, zinc metal, Zinc, zinc futures, trend line'),
  author_en = COALESCE(NULLIF(author_en, ''), 'Alan Felez Analysts'),
  updated_at = now()
WHERE slug = 'zinc-technical-analysis';

UPDATE app.articles SET
  title_en = COALESCE(NULLIF(title_en, ''), 'Soft vs hard aluminium: a guide to telling aluminium scrap apart'),
  summary_en = COALESCE(NULLIF(summary_en, ''), 'The market splits aluminium scrap into two main groups, soft and hard, with different prices. This article explains what each one is, where it comes from and how to tell them apart.'),
  keywords_en = COALESCE(NULLIF(keywords_en, ''), 'soft aluminium, hard aluminium, aluminium scrap, aluminium scrap price, drink cans, aluminium profile'),
  author_en = COALESCE(NULLIF(author_en, ''), 'Alan Felez Editorial'),
  body_en = COALESCE(NULLIF(body_en, ''), '<p>Aluminium scrap is one of the most traded metal scraps in the Iranian market. Anyone who buys or sells a load of aluminium for the first time soon meets two terms: <strong>soft aluminium</strong> and <strong>hard aluminium</strong> (in Persian, «dry» aluminium). The two differ in price, use and the way they are melted. If you cannot tell them apart, you may trade a load at the wrong price.</p>
<h2>What is soft aluminium?</h2>
<p>Soft aluminium comes from parts shaped by rolling, extrusion or drawing. These parts are usually made of alloys with small amounts of other elements, so their aluminium content is higher. Common examples:</p>
<ul><li>Profile bars (doors, windows and facades)</li><li>Soft drink and beverage cans</li><li>Aluminium sheet, foil and utensils</li><li>Aluminium wire and cable</li><li>Aluminium radiators</li></ul>
<p>Soft aluminium bends and can be hammered into shape. Remelted, it can make a product close in quality to the original. That is why it is usually priced higher than hard aluminium.</p>
<h2>What is hard aluminium?</h2>
<p>Hard aluminium comes from cast parts, made by pouring molten metal into a mould. Casting alloys contain more silicon and sometimes more copper, so the melt flows more easily in the mould. Common examples:</p>
<ul><li>Pistons</li><li>Cylinder heads and engine blocks</li><li>Car wheels</li><li>Gearboxes and cast parts of cars and motorcycles</li></ul>
<p>Hard aluminium is hard and brittle. It breaks instead of bending. It is usually used to cast new parts, and its price is below that of soft aluminium.</p>
<figure><a href="/articles/soft-vs-hard-aluminum-scrap/compare.jpg"><img src="/articles/soft-vs-hard-aluminum-scrap/compare.jpg" alt="Comparison table of soft and hard aluminium: how the part is made, examples, bend test, fracture surface and price" width="1200" height="675"></a><figcaption>Soft and hard aluminium at a glance</figcaption></figure>
<h2>How to tell soft from hard</h2>
<ul><li><strong>Bend test:</strong> bend a thin piece. Soft aluminium bends; hard aluminium cracks or breaks.</li><li><strong>Fracture surface:</strong> a break in hard aluminium is usually grainy and dull.</li><li><strong>Where the part comes from:</strong> a cast part (piston, cylinder head, wheel) is almost always hard. A rolled or extruded one (profile, sheet, can) is soft.</li><li><strong>Sound:</strong> when struck, hard aluminium gives a drier, shorter sound. This takes experience.</li></ul>
<h2>What lowers the price of an aluminium load?</h2>
<figure><a href="/articles/soft-vs-hard-aluminum-scrap/price-factors.jpg"><img src="/articles/soft-vs-hard-aluminum-scrap/price-factors.jpg" alt="Four things that lower the price of an aluminium load: mixing, moisture, oil and mud, foreign material" width="1200" height="675"></a></figure>
<ul><li><strong>Mixing soft and hard:</strong> a mixed load is usually priced as the cheaper kind. Sorting the two raises its value.</li><li><strong>Moisture:</strong> in aluminium scrap, especially turnings and cans, water adds weight and the buyer deducts it.</li><li><strong>Oil and dirt:</strong> oily turnings and muddy loads give a lower melting yield.</li><li><strong>Foreign material:</strong> iron, screws, plastic, rubber and paint stuck to a part reduce the useful weight.</li></ul>
<h2>Summary</h2>
<p>Soft aluminium comes from rolled and extruded parts, bends and is usually more expensive. Hard aluminium comes from cast parts, breaks and is cheaper. Keep the load sorted, dry and clean to get the best price.</p>
<p>See today''s prices of soft and hard aluminium scrap, aluminium ingot and the world aluminium price on the <a href="/en/prices/aluminum">aluminium price today</a> page.</p>
<h2>Common questions</h2>
<h3>Is an aluminium wheel soft or hard?</h3>
<p>Car wheels are usually cast and are counted as hard aluminium in the market.</p>
<h3>Which group are drink cans in?</h3>
<p>Drink cans are made of rolled sheet and are soft aluminium.</p>
<h3>Why does the buyer deduct for moisture?</h3>
<p>Water is part of the weighed load but is lost in melting. This matters most with turnings and cans, which hold water.</p>
<h3>Where can I see today''s aluminium scrap price?</h3>
<p>On Alan Felez''s <a href="/en/prices/aluminum">aluminium price today</a> page, with the source and the time of the last update.</p>
<blockquote><p>The prices and explanations in this article are for information. The price of any load depends on its quality, quantity and the terms of the deal.</p></blockquote>
'),
  updated_at = now()
WHERE slug = 'soft-vs-hard-aluminum-scrap';

UPDATE app.articles SET
  title_en = COALESCE(NULLIF(title_en, ''), 'Kinds of copper scrap and how they differ: from bright cable copper to motor windings'),
  summary_en = COALESCE(NULLIF(summary_en, ''), 'Copper scrap is traded under many names, and the price of each depends on its purity and cleanliness. This article covers the most common kinds of copper scrap and what decides their price.'),
  keywords_en = COALESCE(NULLIF(keywords_en, ''), 'copper scrap, copper scrap price, bright cable copper, dark cable copper, motor winding copper, copper pipe, telecom copper'),
  author_en = COALESCE(NULLIF(author_en, ''), 'Alan Felez Editorial'),
  body_en = COALESCE(NULLIF(body_en, ''), '<p>Copper is among the most expensive metals in the scrap market, and the price gap between kinds of copper scrap is large. Two loads of the same weight can have very different prices, depending on kind and cleanliness. This article goes through the most common kinds of copper scrap in the Iranian market.</p>
<figure><a href="/articles/copper-scrap-types/types.jpg"><img src="/articles/copper-scrap-types/types.jpg" alt="Seven common kinds of copper scrap: bright cable, dark cable, telecom, motor winding, copper pipe, granulated and remelted" width="1200" height="675"></a><figcaption>Seven common kinds of copper scrap</figcaption></figure>
<h2>1. Bright cable copper (red)</h2>
<p>Bare, shiny copper wire taken out of cables: no insulation, no tin and no oxidation. It is usually the purest and most expensive copper scrap.</p>
<h2>2. Dark cable copper (black)</h2>
<p>Copper wire whose surface has darkened or oxidised, for example from burning off the insulation or long exposure to air. Because of the oxide and dirt, it is usually cheaper than bright cable copper.</p>
<blockquote><p>Note: burning cable insulation pollutes the air and also lowers the quality of the copper. Stripping it by machine keeps the copper red and shiny.</p></blockquote>
<h2>3. Telecom copper</h2>
<p>Thin wires from telephone and telecom cables. They are sometimes tinned or varnished, and being thin, are harder to strip.</p>
<h2>4. Motor winding copper</h2>
<p>Windings of electric motors, transformers and alternators. The wires carry a varnish (enamel) coating that has to be removed. It is usually priced below cable copper.</p>
<h2>5. Copper pipe</h2>
<p>Copper pipes from air conditioners, refrigerators, boilers and plumbing. Solder, brass fittings or insulation stuck to the pipe lower its price.</p>
<h2>6. Granulated copper</h2>
<p>Small pieces of copper made by granulating cable and separating the insulation. If clean, it is of high purity.</p>
<h2>7. Remelted copper</h2>
<p>Copper that has been melted once into ingots or cast pieces. Its purity depends on what was melted, so its price differs from load to load.</p>
<h2>What sets the price of copper scrap?</h2>
<figure><a href="/articles/copper-scrap-types/price-factors.jpg"><img src="/articles/copper-scrap-types/price-factors.jpg" alt="Five factors of the copper scrap price: purity, insulation and varnish, oxide and burning, attached material, world price and exchange rate" width="1200" height="675"></a></figure>
<ul><li><strong>Purity:</strong> the purer the copper, the closer its price to that of pure copper.</li><li><strong>Insulation, varnish and tin:</strong> any coating that has to be removed lowers the price.</li><li><strong>Oxide and burning:</strong> shiny copper is worth more than dark copper.</li><li><strong>Attached material:</strong> brass, iron, solder and plastic have to be separated.</li><li><strong>World price and exchange rate:</strong> the price of copper scrap in Iran rises and falls with the world copper price and the dollar rate.</li></ul>
<h2>Summary</h2>
<p>Sort copper scrap by kind, remove insulation without burning it and clear the load of foreign material, and you will get a better deal.</p>
<p>See today''s prices of the kinds of copper scrap, copper cathode and the world copper price on the <a href="/en/prices/copper">copper price today</a> page.</p>
<h2>Common questions</h2>
<h3>Which copper scrap is the most expensive?</h3>
<p>Usually bright cable copper, because it is bare, shiny and uninsulated.</p>
<h3>Why is burnt (black) copper cheaper?</h3>
<p>Burning the insulation oxidises the surface and leaves dirt on it. Part of the weight is lost in melting.</p>
<h3>Should fittings be removed from air conditioner copper pipe?</h3>
<p>Yes. Brass fittings, solder and insulation that are left on lower the price.</p>
<h3>Is the copper scrap price linked to the world price?</h3>
<p>Yes. It rises and falls with the world copper price and the dollar rate. See both the world and domestic prices on the <a href="/en/prices/copper">copper price today</a> page.</p>
<blockquote><p>The prices and explanations in this article are for information. The price of any load depends on its quality, quantity and the terms of the deal.</p></blockquote>
'),
  updated_at = now()
WHERE slug = 'copper-scrap-types';

-- +goose Down
-- Nothing: staff can edit any text in the admin.
SELECT 1;
