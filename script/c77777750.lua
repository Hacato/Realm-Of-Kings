local s,id=GetID()
Duel.LoadScript("necromantic.lua")
local N=Necromantic
function s.initial_effect(c)
 N.activation(c);N.countercard(c)
 N.effect(c,EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS,EVENT_SPSUMMON_SUCCESS,LOCATION_SZONE,nil,nil,nil,function(e,tp,eg,ep,ev,re)
  if eg:IsExists(Card.IsRitualMonster,1,nil) and (not re or not re:GetHandler():IsCode(id)) then c:AddCounter(N.COUNTER,1) end
 end)
 local tg,op=N.search(function(tc) return N.rit(tc) or N.rspell(tc) end,LOCATION_GRAVE)
 N.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_SZONE,nil,nil,tg,op,nil,N.countercost(2),CATEGORY_TOHAND):SetDescription(aux.Stringid(id,2))
 local function f(tc,e,tp) return N.rit(tc) and tc:IsCanBeSpecialSummoned(e,SUMMON_TYPE_RITUAL,tp,false,false) end
 N.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_SZONE,nil,nil,function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(f),tp,LOCATION_GRAVE,0,1,nil,e,tp) end
 end,function(e,tp)
  local ft=Duel.GetLocationCount(tp,LOCATION_MZONE);if ft<=0 then return end
  local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(f),tp,LOCATION_GRAVE,0,nil,e,tp);local ct=math.min(ft,#g)
  if Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT) then ct=math.min(ct,1) end
  if ct<=0 then return end
  if #g>ct then Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON);g=g:Select(tp,ct,ct,nil) end
  for tc in g:Iter() do
   if Duel.SpecialSummonStep(tc,SUMMON_TYPE_RITUAL,tp,tp,false,false,POS_FACEUP) then
    N.single(tc,EFFECT_EXTRA_ATTACK,1)
    local es=Effect.CreateEffect(tc);es:SetType(EFFECT_TYPE_FIELD);es:SetCode(EFFECT_CANNOT_ACTIVATE);es:SetRange(LOCATION_MZONE);es:SetProperty(EFFECT_FLAG_PLAYER_TARGET);es:SetTargetRange(0,1);es:SetValue(1);es:SetCondition(function(e) return Duel.GetAttacker()==e:GetHandler() end);es:SetReset(RESET_EVENT|RESETS_STANDARD);tc:RegisterEffect(es)
   end
  end
  Duel.SpecialSummonComplete()
 end,nil,N.countercost(6),CATEGORY_SPECIAL_SUMMON):SetDescription(aux.Stringid(id,3))
end
