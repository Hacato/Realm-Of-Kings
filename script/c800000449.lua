--Fancy HERO Gardenia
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
 e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE+EFFECT_FLAG_CANNOT_DISABLE)
 e2:SetRange(LOCATION_MZONE|LOCATION_GRAVE)
 e2:SetCode(EFFECT_ADD_CODE)
 e2:SetValue(800000384)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetType(EFFECT_TYPE_FIELD)
 e3:SetRange(LOCATION_MZONE)
 e3:SetTargetRange(LOCATION_MZONE,0)
 e3:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
 e3:SetTarget(aux.TargetBoolFunction(Card.IsSetCard,0x9008))
 e3:SetValue(1)
 c:RegisterEffect(e3)
 local e4=Effect.CreateEffect(c)
 e4:SetDescription(aux.Stringid(id,0))
 e4:SetType(EFFECT_TYPE_QUICK_O)
 e4:SetRange(LOCATION_MZONE)
 e4:SetCode(EVENT_CHAINING)
 e4:SetCondition(s.con)
 e4:SetOperation(s.op)
 c:RegisterEffect(e4)
end
s.listed_names={800000384,800000410}
s.aurelius_base=800000384
s.listed_series={0x9008}
function s.con(e,tp,eg,ep,ev,re,r,rp)
 if rp~=1-tp or not re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then return false end
 local g=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
 local c=e:GetHandler()
 local tc=g and #g==1 and g:GetFirst()
 return tc and tc~=c and tc:IsFaceup() and tc:IsControler(tp) and tc:IsLocation(LOCATION_MZONE) and tc:IsSetCard(0x9008) and Duel.CheckChainTarget(ev,c)
end
function s.op(e,tp,eg,ep,ev)
 local c=e:GetHandler()
 if c:IsRelateToEffect(e) and c:IsFaceup() and Duel.CheckChainTarget(ev,c) then Duel.ChangeTargetCard(ev,Group.FromCards(c)) end
end
