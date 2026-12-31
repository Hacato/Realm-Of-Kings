local s,id=GetID()
Duel.LoadScript("abyssal_dread.lua")
local A=AbyssalDread
s.listed_series={A.SET}
function s.initial_effect(c)
 Link.AddProcedure(c,aux.FilterBoolFunctionEx(Card.IsAttribute,ATTRIBUTE_WATER),2,2,function(g) return g:IsExists(A.sea,1,nil) end);c:EnableReviveLimit()
 local function sf(tc,e,tp,race) return A.spf(tc,e,tp,A.RACE) and not tc:IsRace(race) end
 local function cf(tc,e,tp) return tc:IsControler(tp) and tc:IsFaceup() and A.sea(tc) and tc:IsAbleToRemoveAsCost() and Duel.IsExistingMatchingCard(sf,tp,LOCATION_DECK,0,1,nil,e,tp,tc:GetRace()) end
 A.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,0,true,function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return true end;Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
 end,function(e,tp)
  if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON);local g=Duel.SelectMatchingCard(tp,sf,tp,LOCATION_DECK,0,1,1,nil,e,tp,e:GetLabel());if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
 end,nil,function(e,tp,eg,ep,ev,re,r,rp,chk)
  local g=c:GetLinkedGroup():Filter(cf,nil,e,tp)
  if chk==0 then return #g>0 end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE);local tc=g:Select(tp,1,1,nil):GetFirst();e:SetLabel(tc:GetRace());Duel.Remove(tc,POS_FACEUP,REASON_COST)
 end,CATEGORY_SPECIAL_SUMMON)
end
