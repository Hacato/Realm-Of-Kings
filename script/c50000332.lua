--Water Cyclone
local s,id=GetID()
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetType(EFFECT_TYPE_ACTIVATE)
 e1:SetCode(EVENT_ATTACK_ANNOUNCE)
 e1:SetCountLimit(1,{id,0})
 e1:SetCondition(s.condition)
 e1:SetOperation(s.activate)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOKEN)
 e2:SetType(EFFECT_TYPE_IGNITION)
 e2:SetRange(LOCATION_GRAVE)
 e2:SetCountLimit(1,{id,1})
 e2:SetCost(Cost.SelfBanish)
 e2:SetTarget(s.sptg)
 e2:SetOperation(s.spop)
 c:RegisterEffect(e2)
end
s.listed_names={50000320,50000324,50000322}
function s.condition(e,tp)
 local tc=Duel.GetAttackTarget()
 return tc and tc:IsFaceup() and tc:IsCode(50000320)
  and Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsCode,50000324),tp,LOCATION_MZONE,0,1,nil)
end
function s.activate(e,tp,eg,ep,ev,re,r,rp)
 if Duel.NegateAttack() then Duel.SkipPhase(Duel.GetTurnPlayer(),PHASE_BATTLE,RESET_PHASE|PHASE_BATTLE_STEP,1) end
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsPlayerCanSpecialSummonMonster(tp,50000322,0,TYPES_TOKEN,0,0,2,RACE_AQUA,ATTRIBUTE_WATER) end
 Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,1,tp,0)
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,0)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsPlayerCanSpecialSummonMonster(tp,50000322,0,TYPES_TOKEN,0,0,2,RACE_AQUA,ATTRIBUTE_WATER) then
  local tc=Duel.CreateToken(tp,50000322)
  Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
 end
end
