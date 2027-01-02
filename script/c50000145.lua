--Winged-Cat Support
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetCategory(CATEGORY_EQUIP)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
function s.filter(c)
 return c:IsType(TYPE_XYZ)
end
function s.linkfilter(c)
 return c:IsFaceup() and c:IsType(TYPE_LINK) and c:IsRace(RACE_DRAGON)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and s.filter(chkc) end
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.IsExistingTarget(s.filter,tp,LOCATION_GRAVE,0,1,nil)
  and Duel.IsExistingMatchingCard(s.linkfilter,tp,LOCATION_MZONE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
 local g=Duel.SelectTarget(tp,s.filter,tp,LOCATION_GRAVE,0,1,1,nil)
 Duel.SetOperationInfo(0,CATEGORY_EQUIP,g,1,tp,0)
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
 local tc=Duel.GetFirstTarget()
 if not tc or not tc:IsRelateToEffect(e) or Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
 local lc=Duel.SelectMatchingCard(tp,s.linkfilter,tp,LOCATION_MZONE,0,1,1,nil):GetFirst()
 if not lc or not Duel.Equip(tp,tc,lc,true) then return end
 local e1=Effect.CreateEffect(e:GetHandler())
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_EQUIP_LIMIT)
 e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
 e1:SetValue(function(e,c) return c==e:GetLabelObject() end)
 e1:SetLabelObject(lc)
 e1:SetReset(RESET_EVENT|RESETS_STANDARD)
 tc:RegisterEffect(e1)
 local e2=Effect.CreateEffect(e:GetHandler())
 e2:SetType(EFFECT_TYPE_EQUIP)
 e2:SetCode(EFFECT_DIRECT_ATTACK)
 e2:SetReset(RESET_EVENT|RESETS_STANDARD)
 tc:RegisterEffect(e2)
end
