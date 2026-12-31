local s,id=GetID()
Duel.LoadScript("biome.lua")
local B=BiomeCustom
s.listed_series={B.SET}
function s.initial_effect(c)
 local function f(tc,e,tp) return tc:IsRace(RACE_PLANT) and tc:IsLevel(1) and tc:IsType(TYPE_EFFECT) and tc:IsCanBeSpecialSummoned(e,0,tp,false,false) end
 B.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_HAND,0,id,function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(B.disc,tp,LOCATION_HAND,0,1,nil) and Duel.IsExistingMatchingCard(f,tp,LOCATION_DECK,0,1,nil,e,tp) end
 end,function(e,tp)
  if not B.discard(tp) or Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON);local g=Duel.SelectMatchingCard(tp,f,tp,LOCATION_DECK,0,1,1,nil,e,tp);if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
 end,nil,B.reveal,CATEGORY_SPECIAL_SUMMON)
 B.effect(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_TO_GRAVE,nil,1,{id,1},B.sptg(5,99,POS_FACEUP_DEFENSE),function(e,tp) B.sp(e,tp,5,99,POS_FACEUP_DEFENSE) end,B.notown,nil,CATEGORY_SPECIAL_SUMMON,EFFECT_FLAG_DELAY)
end
