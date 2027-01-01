--Demolition Twin Princesses Haut-de-Chausses
--Rush-to-TCG implementation: Maren Vale
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcMix(c,true,true,800000528,800000529)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_FIELD)
 e1:SetCode(EFFECT_CANNOT_TO_HAND)
 e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
 e1:SetRange(LOCATION_MZONE)
 e1:SetTargetRange(LOCATION_SZONE|LOCATION_FZONE,0)
 e1:SetCondition(function(e) return Duel.IsTurnPlayer(1-e:GetHandlerPlayer()) end)
 e1:SetValue(function(e,c,p,reason,re) return (reason&REASON_EFFECT)~=0 end)
 c:RegisterEffect(e1)
 local e2=e1:Clone()
 e2:SetCode(EFFECT_CANNOT_TO_DECK)
 c:RegisterEffect(e2)
end
s.listed_names={800000528,800000529}
