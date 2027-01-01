--Fancy HERO Morgana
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
 e2:SetValue(800000387)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetType(EFFECT_TYPE_FIELD)
 e3:SetRange(LOCATION_MZONE)
 e3:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
 e3:SetTargetRange(0,1)
 e3:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
 c:RegisterEffect(e3)
 local e4=Effect.CreateEffect(c)
 e4:SetDescription(aux.Stringid(id,0))
 e4:SetCategory(CATEGORY_DESTROY)
 e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
 e4:SetCode(EVENT_DESTROYED)
 e4:SetProperty(EFFECT_FLAG_CARD_TARGET|EFFECT_FLAG_DELAY)
 e4:SetTarget(s.destg)
 e4:SetOperation(s.desop)
 c:RegisterEffect(e4)
 local e5=Effect.CreateEffect(c)
 e5:SetDescription(aux.Stringid(id,1))
 e5:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e5:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
 e5:SetRange(LOCATION_GRAVE)
 e5:SetCode(EVENT_DRAW)
 e5:SetProperty(EFFECT_FLAG_DELAY)
 e5:SetCondition(s.spcon)
 e5:SetTarget(s.sptg)
 e5:SetOperation(s.spop)
 c:RegisterEffect(e5)
end
s.listed_names={800000387,800000410}
s.aurelius_base=800000387
s.listed_series={0x9008}
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(LOCATION_MZONE) and chkc:IsFaceup() end
 if chk==0 then return Duel.IsExistingTarget(Card.IsFaceup,tp,0,LOCATION_MZONE,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 local g=Duel.SelectTarget(tp,Card.IsFaceup,tp,0,LOCATION_MZONE,1,1,nil)
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
function s.desop(e,tp)
 local tc=Duel.GetFirstTarget()
 if tc and tc:IsRelateToEffect(e) and tc:IsFaceup() then Duel.Destroy(tc,REASON_EFFECT) end
end
function s.spcon(e,tp,eg,ep)
 return ep==tp and Duel.IsTurnPlayer(tp) and Duel.IsPhase(PHASE_DRAW)
end
function s.filter(c,e,tp)
 return c:IsLocation(LOCATION_HAND) and c:IsSetCard(0x9008) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and eg:IsExists(s.filter,1,nil,e,tp) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)
 local g=eg:Filter(s.filter,nil,e,tp):Select(tp,1,1,nil)
 local tc=g:GetFirst()
 Duel.ConfirmCards(1-tp,tc)
 tc:CreateEffectRelation(e)
 e:SetLabelObject(tc)
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,tc,1,0,0)
end
function s.spop(e,tp)
 local tc=e:GetLabelObject()
 if tc and tc:IsRelateToEffect(e) and tc:IsLocation(LOCATION_HAND) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP) end
end
