--The Seven Dragon Balls
local s,id=GetID()
function s.initial_effect(c)
 c:SetUniqueOnField(1,1,id)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 c:RegisterEffect(e)
 local e1=Fusion.CreateSummonEff({handler=c,fusfilter=function(c) return c:IsRace(RACE_FIEND) or c:IsType(TYPE_PENDULUM) end})
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetType(EFFECT_TYPE_IGNITION)
 e1:SetCode(0)
 e1:SetRange(LOCATION_SZONE)
 e1:SetCountLimit(1)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetCategory(CATEGORY_TOHAND)
 e2:SetType(EFFECT_TYPE_IGNITION)
 e2:SetRange(LOCATION_GRAVE)
 e2:SetCountLimit(1,id)
 e2:SetCost(Cost.Discard())
 e2:SetTarget(s.tg)
 e2:SetOperation(s.op)
 c:RegisterEffect(e2)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return e:GetHandler():IsAbleToHand() end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,0,0)
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 if c:IsRelateToEffect(e) then Duel.SendtoHand(c,nil,REASON_EFFECT) end
end
