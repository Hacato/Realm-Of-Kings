--Fancy HERO Kosmos/Assault Mode
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_SINGLE)
 e:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
 e:SetCode(EFFECT_SPSUMMON_CONDITION)
 e:SetValue(aux.FALSE)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_SINGLE)
 e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 e2:SetValue(1)
 c:RegisterEffect(e2)
 local e3=e2:Clone()
 e3:SetCode(EFFECT_DIRECT_ATTACK)
 c:RegisterEffect(e3)
 local e4=Effect.CreateEffect(c)
 e4:SetType(EFFECT_TYPE_FIELD)
 e4:SetRange(LOCATION_MZONE)
 e4:SetTargetRange(LOCATION_MZONE,0)
 e4:SetCode(EFFECT_CANNOT_ATTACK)
 e4:SetTarget(function(e,c) return c~=e:GetHandler() end)
 c:RegisterEffect(e4)
 local e5=Effect.CreateEffect(c)
 e5:SetDescription(aux.Stringid(id,0))
 e5:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e5:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
 e5:SetCode(EVENT_BATTLE_DESTROYED)
 e5:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e5:SetTarget(s.tg)
 e5:SetOperation(s.op)
 c:RegisterEffect(e5)
end
s.listed_names={80280737,800000392}
s.assault_mode=800000392
s.listed_series={0x9008,0x1a01,0x104f}
function s.filter(c,e,tp)
 return c:IsCode(800000392) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and s.filter(chkc,e,tp) end
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingTarget(s.filter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectTarget(tp,s.filter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
 local tc=Duel.GetFirstTarget()
 if tc and tc:IsRelateToEffect(e) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
  Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
 end
end
