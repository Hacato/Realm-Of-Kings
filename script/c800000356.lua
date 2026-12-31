--Heroic Champion - Durendal
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 Xyz.AddProcedure(c,aux.FilterBoolFunctionEx(Card.IsRace,RACE_WARRIOR),5,2,s.ovfilter,aux.Stringid(id,0))
 local e0=Effect.CreateEffect(c)
 e0:SetType(EFFECT_TYPE_SINGLE)
 e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
 e0:SetCode(EFFECT_CANNOT_BE_XYZ_MATERIAL)
 e0:SetValue(1)
 c:RegisterEffect(e0)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e1:SetRange(LOCATION_MZONE)
 e1:SetCode(EFFECT_SET_BASE_ATTACK)
 e1:SetCondition(s.matcon)
 e1:SetValue(function(e) return e:GetHandler():GetTextAttack()*2 end)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_SINGLE)
 e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e2:SetRange(LOCATION_MZONE)
 e2:SetCode(EFFECT_IMMUNE_EFFECT)
 e2:SetValue(function(e,te) return s.matcon(e) and te:IsMonsterEffect() and te:GetOwnerPlayer()~=e:GetHandlerPlayer() end)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetDescription(aux.Stringid(id,1))
 e3:SetType(EFFECT_TYPE_IGNITION)
 e3:SetRange(LOCATION_MZONE)
 e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e3:SetCountLimit(1)
 e3:SetCost(s.cost)
 e3:SetTarget(s.target)
 e3:SetOperation(s.operation)
 c:RegisterEffect(e3)
end
s.listed_series={SET_HEROIC}
function s.ovfilter(c)
 return c:IsType(TYPE_XYZ) and c:IsRank(4) and c:IsSetCard(SET_HEROIC)
end
function s.matfilter(c)
 return c:IsType(TYPE_XYZ) and c:IsSetCard(SET_HEROIC)
end
function s.matcon(e)
 return e:GetHandler():GetOverlayGroup():IsExists(s.matfilter,1,nil)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return c:CheckRemoveOverlayCard(tp,2,REASON_COST) end
 c:RemoveOverlayCard(tp,2,2,REASON_COST)
end
function s.filter(c)
 return c:IsType(TYPE_XYZ) and c:IsRankBelow(4) and c:IsSetCard(SET_HEROIC)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and s.filter(chkc) end
 if chk==0 then return Duel.IsExistingTarget(s.filter,tp,LOCATION_GRAVE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
 Duel.SelectTarget(tp,s.filter,tp,LOCATION_GRAVE,0,1,1,nil)
end
function s.operation(e,tp)
 local c=e:GetHandler()
 local tc=Duel.GetFirstTarget()
 if not c:IsRelateToEffect(e) or not c:IsFaceup() or not tc or not tc:IsRelateToEffect(e) then return end
 local code=tc:GetOriginalCode()
 local reset=RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END
 c:CopyEffect(code,reset,2)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_CHANGE_CODE)
 e1:SetValue(code)
 e1:SetReset(reset,2)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,2))
 e2:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
 e2:SetCode(EFFECT_OVERLAY_REMOVE_REPLACE)
 e2:SetRange(LOCATION_MZONE)
 e2:SetLabelObject(e)
 e2:SetCondition(s.replacecon)
 e2:SetOperation(function(e,tp,eg,ep,ev) Duel.Hint(HINT_CARD,0,id) return math.max(ev&0xffff,ev>>16) end)
 e2:SetReset(reset,2)
 c:RegisterEffect(e2)
end
function s.replacecon(e,tp,eg,ep,ev,re,r,rp)
 -- Waive detach costs on gained effects, never on Durendal's original copy activation
 -- or on mandatory material detachment as part of resolution.
 return (r&REASON_COST)~=0 and re and re:IsActivated() and re:IsActiveType(TYPE_XYZ)
  and re:GetHandler()==e:GetHandler() and re~=e:GetLabelObject() and ep==e:GetHandlerPlayer()
end
