--The Sacred Stone of Frelia
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_ACTIVATE);e:SetCode(EVENT_FREE_CHAIN);e:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH);e:SetTarget(s.tg);e:SetOperation(s.op);c:RegisterEffect(e)
end
s.listed_series={0x816}
function s.filter(c) return c:IsFaceup() and c:IsSetCard(0x816) and c:IsType(TYPE_LINK) end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and s.filter(chkc) end
 if chk==0 then return Duel.IsExistingTarget(s.filter,tp,LOCATION_MZONE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP);Duel.SelectTarget(tp,s.filter,tp,LOCATION_MZONE,0,1,1,nil)
end
function s.op(e,tp)
 local tc=Duel.GetFirstTarget()
 if not tc or not tc:IsRelateToEffect(e) or not tc:IsFaceup() then return end
 local reset=RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END
 tc:RegisterFlagEffect(id,reset,0,1)
 for _,code in ipairs({EFFECT_SYNCHRO_LEVEL,EFFECT_XYZ_LEVEL}) do
  local e1=Effect.CreateEffect(e:GetHandler())
  e1:SetType(EFFECT_TYPE_SINGLE);e1:SetCode(code);e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE);e1:SetRange(LOCATION_MZONE)
  if code==EFFECT_XYZ_LEVEL then e1:SetValue(function(e,c,xc) return xc and xc:IsSetCard(0x816) and (3|(6<<16)) or 0 end)
  else e1:SetValue(function(e,sc) return sc and sc:IsSetCard(0x816) and (3|(6<<16)) or 0 end) end
  e1:SetReset(reset);tc:RegisterEffect(e1)
 end
end
