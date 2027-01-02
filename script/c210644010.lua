--Darker Ruler Ha Des
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 Link.AddProcedure(c,aux.FilterBoolFunctionEx(Card.IsRace,RACE_FIEND),2)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_FIELD)
 e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
 e1:SetCode(EFFECT_CANNOT_ACTIVATE)
 e1:SetRange(LOCATION_MZONE)
 e1:SetTargetRange(0,1)
 e1:SetValue(1)
 e1:SetCondition(s.actcon)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,0))
 e2:SetType(EFFECT_TYPE_IGNITION)
 e2:SetRange(LOCATION_MZONE)
 e2:SetCost(Cost.PayLP(1000))
 e2:SetOperation(s.operation)
 c:RegisterEffect(e2)
end
-- Standard battle response restriction: any face-up Fiend controlled by this card's controller.
function s.actfilter(c,tp)
 return c and c:IsFaceup() and c:IsRace(RACE_FIEND) and c:IsControler(tp)
end
function s.actcon(e)
 local tp=e:GetHandlerPlayer()
 return s.actfilter(Duel.GetAttacker(),tp) or s.actfilter(Duel.GetAttackTarget(),tp)
end
function s.operation(e,tp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) or not c:IsFaceup() then return end
 local op=Duel.SelectOption(tp,aux.Stringid(id,1),aux.Stringid(id,2),aux.Stringid(id,3))
 -- No printed once-per-turn for the purchased abilities. Each is a temporary
 -- continuous ability of this face-up Link, so it leaves when the Link leaves.
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_FIELD)
 e1:SetRange(LOCATION_MZONE)
 e1:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,2)
 if op==0 then
  e1:SetCode(EFFECT_DISABLE)
  e1:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
  e1:SetTarget(function(e,tc) return tc~=e:GetHandler() and not tc:IsRace(RACE_FIEND) end)
 else
  e1:SetCode(EFFECT_CANNOT_ACTIVATE)
  e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
  e1:SetTargetRange(1,1)
  e1:SetValue(op==1 and s.aclimit_gy or s.aclimit_hand)
 end
 c:RegisterEffect(e1)
end
function s.aclimit_gy(e,re,tp)
 local loc=re:GetActivateLocation()
 return (loc==LOCATION_GRAVE or loc==LOCATION_REMOVED) and re:IsMonsterEffect()
  and not re:GetHandler():IsRace(RACE_FIEND)
end
function s.aclimit_hand(e,re,tp)
 return re:GetActivateLocation()==LOCATION_HAND and re:IsMonsterEffect()
  and not re:GetHandler():IsRace(RACE_FIEND)
end
