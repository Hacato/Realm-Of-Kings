local s,id=GetID()
Duel.LoadScript("penguin_custom.lua")
local P=PenguinCustom
s.listed_series={P.SET}
function s.initial_effect(c)
 local e=Effect.CreateEffect(c);e:SetType(EFFECT_TYPE_SINGLE);e:SetCode(EFFECT_XYZ_LEVEL);e:SetProperty(EFFECT_FLAG_SINGLE_RANGE);e:SetRange(LOCATION_MZONE);e:SetValue(function(e,tc,rc) local lv=e:GetHandler():GetLevel();if rc:IsAttribute(ATTRIBUTE_WATER) then return 4,lv end;return lv end);c:RegisterEffect(e)
 P.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_HAND,0,id,function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false) and not Duel.IsExistingMatchingCard(function(tc) return not (tc:IsFaceup() and tc:IsAttribute(ATTRIBUTE_WATER)) end,tp,LOCATION_MZONE,0,1,nil) end
  Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,tp,LOCATION_HAND)
 end,function(e,tp)
  if not c:IsRelateToEffect(e) or Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)==0 then return end
  local f=aux.NecroValleyFilter(P.spfilter)
  if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(f,tp,LOCATION_GRAVE,0,1,nil,e,tp,POS_FACEUP) and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then
   Duel.BreakEffect();Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON);local g=Duel.SelectMatchingCard(tp,f,tp,LOCATION_GRAVE,0,1,1,nil,e,tp,POS_FACEUP);if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
  end
 end,nil,nil,CATEGORY_SPECIAL_SUMMON)
end
