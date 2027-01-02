--Whitewing Est
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetCategory(CATEGORY_DAMAGE)
 e:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_F)
 e:SetCode(EVENT_BE_MATERIAL)
 e:SetCountLimit(1,id)
 e:SetCondition(s.condition)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end
function s.condition(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 local rc=c:GetReasonCard()
 return c:IsLocation(LOCATION_GRAVE) and (r&REASON_SYNCHRO)~=0 and rc and rc:IsRace(RACE_WARRIOR)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,300)
end
function s.operation(e,tp) Duel.Damage(1-tp,300,REASON_EFFECT) end
