--Astral Accord — Vesper, Phase Warden
-- Original design: Astra Hacato; implementation: Maren Vale
local s,id=GetID()
local SET=0x1a04
local OBS=800000480
local FORECAST=0x1a4
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O)
 e1:SetCode(EVENT_REMOVE)
 e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e1:SetRange(LOCATION_HAND)
 e1:SetProperty(EFFECT_FLAG_DELAY)
 e1:SetCondition(s.spcon)
 e1:SetTarget(s.sptg)
 e1:SetOperation(s.spop)
 e1:SetCountLimit(1,id)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetType(EFFECT_TYPE_QUICK_O)
 e2:SetCode(EVENT_CHAINING)
 e2:SetCategory(CATEGORY_REMOVE)
 e2:SetRange(LOCATION_MZONE)
 e2:SetCondition(s.rmcon)
 e2:SetTarget(s.rmtg)
 e2:SetOperation(s.rmop)
 e2:SetCountLimit(1,{id,1})
 c:RegisterEffect(e2)
end
s.listed_series={SET}
function s.spcon(e,tp,eg)
 return eg:IsExists(function(c) return c:IsFaceup() and c:IsPreviousControler(tp) and c:IsPreviousLocation(LOCATION_ONFIELD) and c:IsPreviousSetCard(SET) end,1,nil)
end
function s.rmfilter(c,tp,re)
 return c:IsFaceup() and c:IsControler(tp) and c:IsLocation(LOCATION_MZONE) and c:IsSetCard(SET) and c:IsAbleToRemove() and c:IsRelateToEffect(re)
end
function s.rmcon(e,tp,eg,ep,ev,re,r,rp)
 if rp==tp or not re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then return false end
 local g=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
 return g and g:IsExists(s.rmfilter,1,e:GetHandler(),tp,re)
end
function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_MZONE)
end
function s.rmop(e,tp,eg,ep,ev,re,r,rp)
 local g=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
 if not g then return end
 g=g:Filter(s.rmfilter,e:GetHandler(),tp,re)
 if #g==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
 local tc=g:Select(tp,1,1,nil):GetFirst()
 aux.RemoveUntil(tc,POS_FACEUP,REASON_EFFECT,PHASE_END,id,e,tp,aux.DefaultFieldReturnOp)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,tp,0)
end
function s.spop(e,tp)
 local c=e:GetHandler()
 if c:IsRelateToEffect(e) then Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP) end
end
