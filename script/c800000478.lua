--Astral Accord — Aegis, Sanctuary Keeper
-- Original design: Astra Hacato; implementation: Maren Vale
local s,id=GetID()
local SET=0x1a04
local OBS=800000480
local FORECAST=0x1a4
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetType(EFFECT_TYPE_IGNITION)
 e1:SetCode(0)
 e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e1:SetRange(LOCATION_HAND)
 e1:SetCondition(s.spcon)
 e1:SetCost(s.spcost)
 e1:SetTarget(s.sptg)
 e1:SetOperation(s.spop)
 e1:SetCountLimit(1,id)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_FIELD)
 e2:SetCode(EFFECT_CANNOT_BE_BATTLE_TARGET)
 e2:SetRange(LOCATION_MZONE)
 e2:SetTarget(function(e,c) return c:IsFaceup() and c:IsSetCard(SET) and c~=e:GetHandler() end)
 e2:SetValue(1)
 e2:SetTargetRange(LOCATION_MZONE,0)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetDescription(aux.Stringid(id,1))
 e3:SetType(EFFECT_TYPE_QUICK_O)
 e3:SetCode(EVENT_CHAINING)
 e3:SetCategory(CATEGORY_DISABLE)
 e3:SetRange(LOCATION_MZONE)
 e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e3:SetCondition(function(e,tp,eg,ep,ev,re,r,rp) return rp==1-tp and re:IsMonsterEffect() and re:GetActivateLocation()==LOCATION_MZONE end)
 e3:SetCost(s.negcost)
 e3:SetTarget(s.negtg)
 e3:SetOperation(s.negop)
 e3:SetCountLimit(1,{id,1})
 c:RegisterEffect(e3)
end
s.listed_series={SET}
s.counter_list={FORECAST}
function s.spcon(e,tp) return Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsSetCard,SET),tp,LOCATION_MZONE,0,1,nil) end
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsCanRemoveCounter(tp,1,0,FORECAST,1,REASON_COST) end
 Duel.RemoveCounter(tp,1,0,FORECAST,1,REASON_COST)
end
function s.negcost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsCanRemoveCounter(tp,1,0,FORECAST,2,REASON_COST) end
 Duel.RemoveCounter(tp,1,0,FORECAST,2,REASON_COST)
end
function s.negfilter(c) return c:IsFaceup() and c:IsMonster() and not c:IsDisabled() end
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(LOCATION_MZONE) and s.negfilter(chkc) end
 if chk==0 then return Duel.IsExistingTarget(s.negfilter,tp,0,LOCATION_MZONE,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_NEGATE)
 local g=Duel.SelectTarget(tp,s.negfilter,tp,0,LOCATION_MZONE,1,1,nil)
 Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,1,0,0)
end
function s.negop(e,tp)
 local tc=Duel.GetFirstTarget()
 if not tc or not tc:IsFaceup() or not tc:IsRelateToEffect(e) or not tc:IsCanBeDisabledByEffect(e) then return end
 Duel.NegateRelatedChain(tc,RESET_TURN_SET)
 local e1=Effect.CreateEffect(e:GetHandler())
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_DISABLE)
 e1:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
 tc:RegisterEffect(e1)
 local e2=e1:Clone()
 e2:SetCode(EFFECT_DISABLE_EFFECT)
 e2:SetValue(RESET_TURN_SET)
 tc:RegisterEffect(e2)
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
