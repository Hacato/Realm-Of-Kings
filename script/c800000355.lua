--Heroic Challenger - Inherited Lance
local s,id=GetID()
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetCategory(CATEGORY_LEAVE_GRAVE)
 e1:SetType(EFFECT_TYPE_IGNITION)
 e1:SetRange(LOCATION_GRAVE)
 e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e1:SetCost(s.atcost)
 e1:SetTarget(s.attg)
 e1:SetOperation(s.atop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_XMATERIAL)
 e2:SetLabelObject(c)
 e2:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
 e2:SetCondition(s.battlecon)
 e2:SetValue(1)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetType(EFFECT_TYPE_XMATERIAL)
 e3:SetLabelObject(c)
 e3:SetCode(EFFECT_UPDATE_ATTACK)
 e3:SetCondition(s.statcon)
 e3:SetValue(1500)
 c:RegisterEffect(e3)
 local e4=e3:Clone()
 e4:SetCode(EFFECT_UPDATE_DEFENSE)
 c:RegisterEffect(e4)
 local e5=Effect.CreateEffect(c)
 e5:SetType(EFFECT_TYPE_XMATERIAL)
 e5:SetLabelObject(c)
 e5:SetCode(EFFECT_IMMUNE_EFFECT)
 e5:SetValue(s.immval)
 c:RegisterEffect(e5)
 local e6=Effect.CreateEffect(c)
 e6:SetDescription(aux.Stringid(id,1))
 e6:SetType(EFFECT_TYPE_XMATERIAL|EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_F)
 e6:SetLabelObject(c)
 e6:SetCode(EVENT_PHASE|PHASE_END)
 e6:SetRange(LOCATION_MZONE)
 e6:SetCountLimit(1)
 e6:SetCondition(s.rmcon)
 e6:SetOperation(s.rmop)
 c:RegisterEffect(e6)
end
s.listed_series={SET_HEROIC}
function s.costfilter(c,tp)
 return (c:IsLocation(LOCATION_HAND) or c:IsFaceup()) and c:IsAbleToGraveAsCost() and Duel.IsExistingMatchingCard(s.atfilter,tp,LOCATION_MZONE,0,1,c)
end
function s.atcost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_HAND|LOCATION_ONFIELD,0,1,nil,tp) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 local g=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_HAND|LOCATION_ONFIELD,0,1,1,nil,tp)
 Duel.SendtoGrave(g,REASON_COST)
end
function s.atfilter(c)
 return c:IsFaceup() and c:IsType(TYPE_XYZ) and c:IsSetCard(SET_HEROIC)
end
function s.attg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and s.atfilter(chkc) end
 if chk==0 then return Duel.IsExistingTarget(s.atfilter,tp,LOCATION_MZONE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
 Duel.SelectTarget(tp,s.atfilter,tp,LOCATION_MZONE,0,1,1,nil)
end
function s.atop(e,tp)
 local c=e:GetHandler()
 local tc=Duel.GetFirstTarget()
 if c:IsRelateToEffect(e) and tc and tc:IsFaceup() and tc:IsRelateToEffect(e) and not tc:IsImmuneToEffect(e) then
  Duel.Overlay(tc,c)
 end
end
function s.lances(e)
 local c=e:GetHandler()
 if not c:IsType(TYPE_XYZ) or not c:IsRace(RACE_WARRIOR) then return 0 end
 local g=c:GetOverlayGroup():Filter(Card.IsCode,nil,id)
 -- The thresholds describe the Xyz monster, not a separate stacking boost per copy.
 if g:GetFirst()~=e:GetLabelObject() then return 0 end
 return #g
end
function s.battlecon(e) return s.lances(e)>=1 end
function s.statcon(e) return s.lances(e)>=2 end
function s.immval(e,te) return s.lances(e)>=3 and te:GetOwnerPlayer()~=e:GetHandlerPlayer() end
function s.rmcon(e,tp) return Duel.IsTurnPlayer(1-tp) and s.lances(e)>=3 end
function s.rmop(e,tp)
 local c=e:GetHandler()
 if c:GetOverlayCount()>0 then c:RemoveOverlayCard(tp,1,1,REASON_EFFECT) end
end
