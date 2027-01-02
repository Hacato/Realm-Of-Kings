local s,id=GetID()
Duel.LoadScript("abyssal_dread.lua")
local A=AbyssalDread
s.listed_series={A.SET}
function s.initial_effect(c)
 local f=function(tc) return tc:IsFaceup() and tc:HasLevel() and A.sea(tc) end
 A.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_GRAVE,0,id,function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
  Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,tp,LOCATION_GRAVE)
 end,function(e,tp)
  if c:IsRelateToEffect(e) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)>0 then
   local ef=Effect.CreateEffect(c);ef:SetType(EFFECT_TYPE_SINGLE);ef:SetCode(EFFECT_LEAVE_FIELD_REDIRECT);ef:SetProperty(EFFECT_FLAG_CANNOT_DISABLE);ef:SetValue(LOCATION_REMOVED);ef:SetReset(RESET_EVENT|RESETS_REDIRECT);c:RegisterEffect(ef,true)
   A.lock(e,tp)
  end
 end,nil,function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.IsExistingMatchingCard(f,tp,LOCATION_MZONE,0,1,nil) end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP);local tc=Duel.SelectMatchingCard(tp,f,tp,LOCATION_MZONE,0,1,1,nil):GetFirst()
  local v=1;if tc:IsLevelAbove(2) and Duel.SelectOption(tp,aux.Stringid(id,2),aux.Stringid(id,3))==0 then v=-1 end
  local ef=Effect.CreateEffect(c);ef:SetType(EFFECT_TYPE_SINGLE);ef:SetCode(EFFECT_UPDATE_LEVEL);ef:SetValue(v);ef:SetReset(RESET_EVENT|RESETS_STANDARD);tc:RegisterEffect(ef)
 end,CATEGORY_SPECIAL_SUMMON)
 local gfilter=function(tc) return tc:IsRace(RACE_SEASERPENT) and tc:IsAbleToHand() end
 A.effect(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_REMOVE,nil,1,{id,1},function(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
  if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and gfilter(chkc) end
  if chk==0 then return Duel.IsExistingTarget(gfilter,tp,LOCATION_GRAVE,0,1,nil) end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND);local g=Duel.SelectTarget(tp,gfilter,tp,LOCATION_GRAVE,0,1,1,nil);Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
 end,function(e,tp)
  local tc=Duel.GetFirstTarget()
  if tc and tc:IsRelateToEffect(e) and not aux.NecroValleyFilter(aux.TRUE)(tc) then return end
  if tc and tc:IsRelateToEffect(e) and Duel.SendtoHand(tc,nil,REASON_EFFECT)>0 then
   Duel.ConfirmCards(1-tp,tc)
   local function nf(x) return x:IsRace(RACE_SEASERPENT) and x:IsSummonable(true,nil) end
   if Duel.IsExistingMatchingCard(nf,tp,LOCATION_HAND,0,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,4)) then
    Duel.BreakEffect();Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SUMMON);local g=Duel.SelectMatchingCard(tp,nf,tp,LOCATION_HAND,0,1,1,nil);if #g>0 then Duel.Summon(tp,g:GetFirst(),true,nil) end
   end
  end
 end,nil,nil,CATEGORY_TOHAND,EFFECT_FLAG_DELAY|EFFECT_FLAG_CARD_TARGET)
end
