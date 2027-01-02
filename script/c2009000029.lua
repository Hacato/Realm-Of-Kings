local s,id=GetID()
Duel.LoadScript("biome.lua")
Duel.LoadScript("rose_custom.lua")
local B=BiomeCustom; local R=RoseCustom
s.listed_series={R.SET,R.DRAGON,R.BIOME};s.listed_names={R.TOKEN}
function s.initial_effect(c)
 local df=function(tc) return R.family(tc) and tc:IsDiscardable(REASON_EFFECT|REASON_DISCARD) end
 R.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_HAND,0,id,function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(df,tp,LOCATION_HAND,0,1,nil) and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(R.spf),tp,LOCATION_DECK|LOCATION_GRAVE,0,1,nil,e,tp) end
  Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK|LOCATION_GRAVE)
 end,function(e,tp)
  R.edlock(e,tp)
  if Duel.DiscardHand(tp,df,1,1,REASON_EFFECT|REASON_DISCARD)==0 or Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON);local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(R.spf),tp,LOCATION_DECK|LOCATION_GRAVE,0,1,1,nil,e,tp);if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
 end,nil,B.reveal,CATEGORY_SPECIAL_SUMMON)
 local function gyf(tc,e,tp,lv) return tc:IsRace(RACE_PLANT) and tc:HasLevel() and tc:IsLevelBelow(lv) and tc:IsCanBeSpecialSummoned(e,0,tp,true,false) end
 local function rf(tc,e,tp) return tc:IsRitualMonster() and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(gyf),tp,LOCATION_GRAVE,0,1,nil,e,tp,tc:GetLevel()) end
 R.effect(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_TO_GRAVE,nil,1,{id,1},function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(rf,tp,LOCATION_HAND,0,1,nil,e,tp) end
  Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
 end,function(e,tp)
  if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM);local rc=Duel.SelectMatchingCard(tp,rf,tp,LOCATION_HAND,0,1,1,nil,e,tp):GetFirst();if not rc then return end
  Duel.ConfirmCards(1-tp,rc);Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON);local tc=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(gyf),tp,LOCATION_GRAVE,0,1,1,nil,e,tp,rc:GetLevel()):GetFirst();if not tc then return end
  if Duel.SpecialSummonStep(tc,0,tp,tp,true,false,POS_FACEUP) then
   for _,code in ipairs({EFFECT_DISABLE,EFFECT_DISABLE_EFFECT}) do local ef=Effect.CreateEffect(c);ef:SetType(EFFECT_TYPE_SINGLE);ef:SetCode(code);ef:SetReset(R.RESET);tc:RegisterEffect(ef) end
   Duel.SpecialSummonComplete()
  end
 end,B.plantsent,nil,CATEGORY_SPECIAL_SUMMON,EFFECT_FLAG_DELAY)
 local cf=function(tc) return R.family(tc) and tc:IsAbleToGraveAsCost() end
 local lf=function(tc) return R.family(tc) and tc:IsFaceup() and tc:HasLevel() end
 R.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,2,{id,2},function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return R.tokenok(tp) and Duel.IsExistingMatchingCard(lf,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
  Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,0)
 end,function(e,tp)
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP);local tc=Duel.SelectMatchingCard(tp,lf,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil):GetFirst()
  if not tc then return end;local n=Duel.AnnounceNumber(tp,1,2);R.lv(tc,c,n,true);R.token(tp)
 end,nil,function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.IsExistingMatchingCard(cf,tp,LOCATION_HAND|LOCATION_DECK,0,1,nil) end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE);Duel.SendtoGrave(Duel.SelectMatchingCard(tp,cf,tp,LOCATION_HAND|LOCATION_DECK,0,1,1,nil),REASON_COST)
 end,CATEGORY_SPECIAL_SUMMON|CATEGORY_LVCHANGE)
end
