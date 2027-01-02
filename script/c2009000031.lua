local s,id=GetID()
Duel.LoadScript("rose_custom.lua")
local R=RoseCustom
s.listed_series={R.SET,R.DRAGON}
function s.initial_effect(c)
 R.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_HAND,0,id,function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false) and not Duel.IsExistingMatchingCard(function(tc) return not (tc:IsFaceup() and tc:IsRace(RACE_PLANT|RACE_DRAGON)) end,tp,LOCATION_MZONE,0,1,nil) end
  Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,tp,LOCATION_HAND)
 end,function(e,tp) if c:IsRelateToEffect(e) then Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP) end end,nil,nil,CATEGORY_SPECIAL_SUMMON)
 local f=function(tc) return tc:IsFaceup() and tc:IsRace(RACE_PLANT) and tc:HasLevel() end
 local e=R.effect(c,EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O,EVENT_SUMMON_SUCCESS,LOCATION_MZONE,1,{id,1},function(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
  if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and f(chkc) end
  if chk==0 then return Duel.IsExistingTarget(f,tp,LOCATION_MZONE,0,1,nil) end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP);Duel.SelectTarget(tp,f,tp,LOCATION_MZONE,0,1,1,nil)
 end,function(e,tp) local tc=Duel.GetFirstTarget();if tc and tc:IsRelateToEffect(e) and tc:IsFaceup() then R.lv(tc,c,2,false) end end,function(e,tp,eg) return eg:IsExists(aux.FaceupFilter(R.rose),1,nil) end,nil,CATEGORY_LVCHANGE,EFFECT_FLAG_DELAY|EFFECT_FLAG_CARD_TARGET)
 local e2=e:Clone();e2:SetCode(EVENT_SPSUMMON_SUCCESS);c:RegisterEffect(e2)
 local e3=e:Clone();e3:SetCode(EVENT_FLIP_SUMMON_SUCCESS);c:RegisterEffect(e3)
end
