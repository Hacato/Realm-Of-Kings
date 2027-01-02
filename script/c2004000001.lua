local s,id=GetID()
Duel.LoadScript("nemleria_custom.lua")
local N=NemleriaCustom
s.listed_series={N.SET}
s.listed_names={N.DREAM}
function s.initial_effect(c)
 local function f(tc) return N.card(tc) and tc:IsSpellTrap() and tc:IsSSetable() end
 local e=N.effect(c,EFFECT_TYPE_ACTIVATE,EVENT_FREE_CHAIN,nil,0,nil,function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.IsExistingMatchingCard(Card.IsCode,tp,LOCATION_HAND|LOCATION_DECK,0,1,nil,N.DREAM) and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(f),tp,LOCATION_DECK|LOCATION_GRAVE,0,1,c) end
 end,function(e,tp)
  if N.dreamdex(tp,LOCATION_HAND|LOCATION_DECK) then Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET);local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(f),tp,LOCATION_DECK|LOCATION_GRAVE,0,1,1,c);if #g>0 then Duel.SSet(tp,g) end end
 end,nil,nil,CATEGORY_SET);e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 local function ef(tc,e,tp) return tc:IsFacedown() and tc:IsOriginalType(TYPE_EXTRA) and tc:IsCanBeSpecialSummoned(e,0,tp,false,true) end
 local e2=N.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_GRAVE,1,nil,function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(ef,tp,LOCATION_REMOVED,0,1,nil,e,tp) end
 end,function(e,tp)
  if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end;Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON);local tc=Duel.SelectMatchingCard(tp,ef,tp,LOCATION_REMOVED,0,1,1,nil,e,tp):GetFirst()
  if tc and Duel.SpecialSummon(tc,0,tp,tp,false,true,POS_FACEUP)>0 then
   local es=Effect.CreateEffect(c);es:SetType(EFFECT_TYPE_SINGLE);es:SetCode(EFFECT_LEAVE_FIELD_REDIRECT);es:SetProperty(EFFECT_FLAG_CANNOT_DISABLE);es:SetValue(LOCATION_DECK);es:SetReset(RESET_EVENT|RESETS_REDIRECT);tc:RegisterEffect(es,true)
  end
 end,function(e,tp) return Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsCode,N.DREAM),tp,LOCATION_MZONE|LOCATION_PZONE,0,1,nil) end,Cost.SelfBanish,CATEGORY_SPECIAL_SUMMON);e2:SetCountLimit(1,{id,1},EFFECT_COUNT_CODE_DUEL)
end
