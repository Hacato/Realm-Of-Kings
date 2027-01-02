--Gone Fishing!
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetCondition(s.condition)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end
function s.condition(e,tp)
 return Duel.IsPhase(PHASE_MAIN1) and not Duel.CheckPhaseActivity() and Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0)==0
end
function s.filter(c,e,tp)
 return c:IsRace(RACE_FISH) and c:IsLevelBelow(3) and c:IsAttackBelow(1000) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_ATTACK)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>=3 and not Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT) and Duel.GetMatchingGroup(s.filter,tp,LOCATION_DECK,0,nil,e,tp):GetClassCount(Card.GetCode)>=3 end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,3,tp,LOCATION_DECK)
end
function s.operation(e,tp)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<3 or Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT) then return end
 local g=Duel.GetMatchingGroup(s.filter,tp,LOCATION_DECK,0,nil,e,tp)
 local check=function(g) return g:GetClassCount(Card.GetCode)==#g end
 if not aux.SelectUnselectGroup(g,e,tp,3,3,check,0) then return end
 local sg=aux.SelectUnselectGroup(g,e,tp,3,3,check,1,tp,HINTMSG_SPSUMMON)
 local c=e:GetHandler()
 for tc in sg:Iter() do
  if Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP_ATTACK) then
   local e1=Effect.CreateEffect(c)
   e1:SetType(EFFECT_TYPE_SINGLE)
   e1:SetCode(EFFECT_DISABLE)
   e1:SetReset(RESET_EVENT|RESETS_STANDARD)
   tc:RegisterEffect(e1,true)
   local e2=e1:Clone()
   e2:SetCode(EFFECT_DISABLE_EFFECT)
   tc:RegisterEffect(e2,true)
   local e3=e1:Clone()
   e3:SetCode(EFFECT_UNRELEASABLE_SUM)
   e3:SetValue(1)
   tc:RegisterEffect(e3,true)
   local e4=e3:Clone()
   e4:SetCode(EFFECT_UNRELEASABLE_NONSUM)
   tc:RegisterEffect(e4,true)
  end
 end
 Duel.SpecialSummonComplete()
end
