--Fancy HERO Belldandie
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 c:SetUniqueOnField(1,1,id)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_SINGLE)
 e:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
 e:SetCode(EFFECT_SPSUMMON_CONDITION)
 e:SetValue(function(e,se,sp,st) return (st&SUMMON_TYPE_RITUAL)==SUMMON_TYPE_RITUAL and se and se:GetHandler():IsCode(800000435) end)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,0))
 e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
 e2:SetCode(EVENT_SPSUMMON_SUCCESS)
 e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e2:SetCondition(function(e) return e:GetHandler():IsSummonType(SUMMON_TYPE_RITUAL) end)
 e2:SetTarget(s.tg)
 e2:SetOperation(s.op)
 c:RegisterEffect(e2)
end
s.listed_series={0x9008,0x1a02}
s.listed_names={800000435}
function s.filter(c) return c:IsFaceup() and (c:IsSetCard(0x9008) or c:IsSetCard(0x1a02)) end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 local c=e:GetHandler()
 if chkc then return chkc~=c and chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and s.filter(chkc) end
 if chk==0 then return Duel.IsExistingTarget(s.filter,tp,LOCATION_MZONE,0,1,c) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
 Duel.SelectTarget(tp,s.filter,tp,LOCATION_MZONE,0,1,1,c)
end
function s.op(e,tp)
 local c=e:GetHandler()
 local tc=Duel.GetFirstTarget()
 if not c:IsRelateToEffect(e) or not c:IsFaceup() or not tc or not tc:IsRelateToEffect(e) or not tc:IsFaceup() then return end
 tc:RegisterFlagEffect(id,RESET_EVENT|RESETS_STANDARD,0,1,c:GetFieldID())
 c:SetCardTarget(tc)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e1:SetRange(LOCATION_MZONE)
 e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
 e1:SetCondition(s.con)
 e1:SetValue(1)
 e1:SetLabelObject(tc)
 e1:SetReset(RESET_EVENT|RESETS_STANDARD)
 c:RegisterEffect(e1)
 local e2=e1:Clone()
 e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 c:RegisterEffect(e2)
end
function s.con(e)
 local c=e:GetHandler()
 local tc=e:GetLabelObject()
 return tc and tc:IsFaceup() and tc:IsLocation(LOCATION_MZONE) and tc:GetFlagEffectLabel(id)==c:GetFieldID() and c:GetCardTarget():IsContains(tc)
end
