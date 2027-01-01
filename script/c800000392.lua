--Fancy HERO Kosmos
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 Synchro.AddProcedure(c,aux.FilterBoolFunction(Card.IsCode,800000391),1,1,Synchro.NonTuner(nil),1,99)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_SINGLE)
 e:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e:SetRange(LOCATION_MZONE)
 e:SetCode(EFFECT_DIRECT_ATTACK)
 e:SetCondition(function(e) return e:GetHandler():IsSynchroSummoned() end)
 c:RegisterEffect(e)
 local e2=e:Clone()
 e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 e2:SetValue(1)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetType(EFFECT_TYPE_SINGLE)
 e3:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
 e3:SetValue(s.redirect)
 c:RegisterEffect(e3)
end
s.listed_series={0x1a00,0x1a01}
s.listed_names={800000391}
function s.redirect(e,c,r)
 local rc=c:GetReasonCard()
 if (r&REASON_SYNCHRO)~=0 and rc and rc:IsSetCard(0x1a01) then return LOCATION_DECK end
 return 0
end
