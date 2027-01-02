-- Original card design by XyLeS09, OTNN-018
local s,id=GetID()
Duel.LoadScript("otnn_2021.lua")
local T=OTNN2021
s.listed_series={T.SET}
function s.initial_effect(c)
 local function df(tc,e,tp,lv) return tc:IsRace(RACE_WARRIOR) and tc:IsLevel(lv) and tc:IsCanBeSpecialSummoned(e,0,tp,false,false) end
 local function f(tc,e,tp) return T.warrior(tc) and tc:HasLevel() and (tc:IsAbleToHand() or (T.no_xyz(tp) and tc:IsCanBeSpecialSummoned(e,0,tp,false,false))) and Duel.IsExistingMatchingCard(df,tp,LOCATION_DECK,0,1,nil,e,tp,tc:GetLevel()) end
 local e=T.effect(c,EFFECT_TYPE_ACTIVATE,EVENT_FREE_CHAIN,nil,0,nil,function(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
  if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and f(chkc,e,tp) end
  if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingTarget(aux.NecroValleyFilter(f),tp,LOCATION_GRAVE,0,1,nil,e,tp) end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET);Duel.SelectTarget(tp,aux.NecroValleyFilter(f),tp,LOCATION_GRAVE,0,1,1,nil,e,tp);Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
 end,function(e,tp)
  local tc=Duel.GetFirstTarget();if not tc or not tc:IsRelateToEffect(e) or Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON);local sc=Duel.SelectMatchingCard(tp,df,tp,LOCATION_DECK,0,1,1,nil,e,tp,tc:GetLevel()):GetFirst()
  if not sc or not Duel.SpecialSummonStep(sc,0,tp,tp,false,false,POS_FACEUP) then return end
  for _,code in ipairs({EFFECT_DISABLE,EFFECT_DISABLE_EFFECT}) do local ef=Effect.CreateEffect(c);ef:SetType(EFFECT_TYPE_SINGLE);ef:SetCode(code);ef:SetReset(T.RESET);sc:RegisterEffect(ef) end
  Duel.SpecialSummonComplete()
  if not tc:IsRelateToEffect(e) or tc:IsHasEffect(EFFECT_NECRO_VALLEY) then return end
  if T.no_xyz(tp) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and tc:IsCanBeSpecialSummoned(e,0,tp,false,false) and (not tc:IsAbleToHand() or Duel.SelectYesNo(tp,aux.Stringid(id,1))) then Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
  else Duel.SendtoHand(tc,nil,REASON_EFFECT);Duel.ConfirmCards(1-tp,tc) end
 end,function(e,tp) return Duel.GetFieldGroupCount(tp,0,LOCATION_MZONE)>Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0) end,nil,CATEGORY_SPECIAL_SUMMON|CATEGORY_TOHAND,EFFECT_FLAG_CARD_TARGET);e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
end
