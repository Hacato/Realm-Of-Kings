--Fancy HERO Sandara Darkflash
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcMix(c,true,true,800000386,800000387)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_SINGLE)
 e:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
 e:SetCode(EFFECT_SPSUMMON_CONDITION)
 e:SetValue(aux.fuslimit)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_SINGLE)
 e2:SetCode(EFFECT_PIERCE)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetDescription(aux.Stringid(id,0))
 e3:SetType(EFFECT_TYPE_IGNITION)
 e3:SetRange(LOCATION_MZONE)
 e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e3:SetCountLimit(1)
 e3:SetTarget(s.distg)
 e3:SetOperation(s.disop)
 c:RegisterEffect(e3)
 local e4=Effect.CreateEffect(c)
 e4:SetDescription(aux.Stringid(id,1))
 e4:SetCategory(CATEGORY_DESTROY)
 e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
 e4:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
 e4:SetCode(EVENT_DESTROYED)
 e4:SetTarget(s.destg)
 e4:SetOperation(s.desop)
 c:RegisterEffect(e4)
end
s.listed_names={800000386,800000387}
function s.distg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(LOCATION_MZONE) and chkc:IsFaceup() end
 if chk==0 then return Duel.IsExistingTarget(Card.IsFaceup,tp,0,LOCATION_MZONE,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
 Duel.SelectTarget(tp,Card.IsFaceup,tp,0,LOCATION_MZONE,1,1,nil)
end
function s.disop(e,tp)
 local c=e:GetHandler()
 local tc=Duel.GetFirstTarget()
 if not c:IsRelateToEffect(e) or not c:IsFaceup() or not tc or not tc:IsRelateToEffect(e) or not tc:IsFaceup() then return end
 tc:RegisterFlagEffect(id,RESET_EVENT|RESETS_STANDARD,0,1)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_FIELD)
 e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
 e1:SetCode(EFFECT_DISABLE)
 e1:SetRange(LOCATION_MZONE)
 e1:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
 e1:SetLabelObject(tc)
 e1:SetLabel(tc:GetFieldID())
 e1:SetTarget(s.distarget)
 e1:SetReset(RESET_EVENT|RESETS_STANDARD)
 c:RegisterEffect(e1)
 local e2=e1:Clone()
 e2:SetCode(EFFECT_DISABLE_EFFECT)
 c:RegisterEffect(e2)
end
function s.distarget(e,tc)
 return tc==e:GetLabelObject() and tc:GetFieldID()==e:GetLabel() and tc:IsFaceup() and tc:GetFlagEffect(id)>0
end
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(LOCATION_MZONE) end
 if chk==0 then return Duel.IsExistingTarget(aux.TRUE,tp,0,LOCATION_MZONE,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 local g=Duel.SelectTarget(tp,aux.TRUE,tp,0,LOCATION_MZONE,1,1,nil)
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
function s.desop(e,tp)
 local tc=Duel.GetFirstTarget()
 if tc and tc:IsRelateToEffect(e) then Duel.Destroy(tc,REASON_EFFECT) end
end
