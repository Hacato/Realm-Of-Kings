--Athena Swipe
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCategory(CATEGORY_DAMAGE)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_ATTACK_ANNOUNCE)
 e:SetCondition(s.con)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
s.listed_names={800000383}
function s.filter(c) return c:IsFaceup() and c:IsCode(800000383) end
function s.con(e,tp)
 local a=Duel.GetAttacker()
 return a and a:IsControler(1-tp) and Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_MZONE,0,1,nil)
end
function s.op(e,tp)
 if not Duel.NegateAttack() then return end
 Duel.SkipPhase(1-tp,PHASE_BATTLE,RESET_PHASE|PHASE_BATTLE_STEP,1)
 local g=Duel.GetMatchingGroup(s.filter,tp,LOCATION_MZONE,0,nil)
 if #g>0 then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
  local tc=g:Select(tp,1,1,nil):GetFirst()
  Duel.Damage(1-tp,math.max(0,tc:GetAttack()),REASON_EFFECT)
 end
 local e1=Effect.CreateEffect(e:GetHandler())
 e1:SetType(EFFECT_TYPE_FIELD)
 e1:SetCode(EFFECT_CANNOT_ATTACK)
 e1:SetTargetRange(LOCATION_MZONE,0)
 e1:SetTarget(aux.TargetBoolFunction(Card.IsCode,800000383))
 e1:SetCondition(function(e) return Duel.IsTurnPlayer(e:GetHandlerPlayer()) end)
 e1:SetReset(RESET_PHASE|PHASE_END|RESET_SELF_TURN)
 Duel.RegisterEffect(e1,tp)
end
