local s,id=GetID()
Duel.LoadScript("necromantic.lua")
local N=Necromantic
function s.initial_effect(c)
 local function f(tc,e,tp) return N.mon(tc) and tc:IsCanBeSpecialSummoned(e,0,tp,false,false) end
 local e=N.effect(c,EFFECT_TYPE_ACTIVATE,EVENT_FREE_CHAIN,nil,nil,nil,function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(f,tp,LOCATION_DECK,0,1,nil,e,tp) end
 end,function(e,tp)
  if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON);local g=Duel.SelectMatchingCard(tp,f,tp,LOCATION_DECK,0,1,1,nil,e,tp)
  if #g>0 and Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)>0 then
   local all=Duel.GetMatchingGroup(aux.FaceupFilter(N.mon),tp,LOCATION_MZONE,LOCATION_MZONE,nil)
   for tc in all:Iter() do N.single(tc,EFFECT_UPDATE_ATTACK,300) end
   local es=Effect.CreateEffect(c);es:SetType(EFFECT_TYPE_FIELD);es:SetCode(EFFECT_INDESTRUCTABLE_EFFECT);es:SetTargetRange(LOCATION_ONFIELD,0);es:SetTarget(function(e,tc) return tc:IsFaceup() and N.card(tc) end);es:SetValue(1);es:SetReset(RESET_PHASE|PHASE_END);Duel.RegisterEffect(es,tp)
  end
 end,nil,nil,CATEGORY_SPECIAL_SUMMON)
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
end
