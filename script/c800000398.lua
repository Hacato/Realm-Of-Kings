--Fancy HERO Lydia
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetRange(LOCATION_MZONE)
 e:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e:SetCountLimit(1)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
function s.filter(c)
 return c:IsFaceup() and c:IsLevelBelow(5) and c:IsRace(RACE_BEAST|RACE_WINGEDBEAST) and not c:IsType(TYPE_TOKEN)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsLocation(LOCATION_MZONE) and s.filter(chkc) end
 if chk==0 then return Duel.IsExistingTarget(s.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
 Duel.SelectTarget(tp,s.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 local tc=Duel.GetFirstTarget()
 if not c:IsRelateToEffect(e) or not c:IsFaceup() or not tc or not tc:IsRelateToEffect(e) or not tc:IsFaceup() then return end
 if tc:IsType(TYPE_EFFECT) then c:CopyEffect(tc:GetOriginalCodeRule(),RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_STANDBY,1) end
end
