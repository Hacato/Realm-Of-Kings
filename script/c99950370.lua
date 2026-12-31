Duel.LoadScript("msmm-later.lua")
local s,id=GetID()
local M=MSMM_LATER
s.listed_series={0x995}
s.listed_names={99950180}
function s.initial_effect(c)
 Duel.AddCustomActivityCounter(id,ACTIVITY_SPSUMMON,function(c) return not (c:IsSetCard(0x995) and c:IsSummonType(SUMMON_TYPE_RITUAL)) end)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH)
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 e:SetCondition(function(e,tp) return Duel.GetCustomActivityCount(id,tp,ACTIVITY_SPSUMMON)>0 end)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,1))
 e1:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
 e1:SetCode(EFFECT_DESTROY_REPLACE)
 e1:SetRange(LOCATION_GRAVE)
 e1:SetTarget(s.reptg)
 e1:SetValue(function(e,c) return s.repfilter(c,e:GetHandlerPlayer()) end)
 e1:SetOperation(function(e,tp) Duel.Remove(e:GetHandler(),POS_FACEUP,REASON_EFFECT|REASON_REPLACE) end)
 c:RegisterEffect(e1)
end
function s.kyubey(c) return c:IsCode(99950180) and c:IsAbleToRemoveAsCost() end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.kyubey,tp,LOCATION_HAND|LOCATION_ONFIELD|LOCATION_GRAVE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
 Duel.Remove(Duel.SelectMatchingCard(tp,s.kyubey,tp,LOCATION_HAND|LOCATION_ONFIELD|LOCATION_GRAVE,0,1,1,nil),POS_FACEUP,REASON_COST)
end
function s.search(c) return c:IsSetCard(0x995) and c:IsMonster() and c:IsAttribute(ATTRIBUTE_DIVINE) and c:IsAbleToHand() end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.search,tp,LOCATION_DECK,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.operation(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 M.search(tp,Duel.SelectMatchingCard(tp,s.search,tp,LOCATION_DECK,0,1,1,nil))
end
function s.repfilter(c,tp) return c:IsControler(tp) and c:IsLocation(LOCATION_MZONE) and c:IsFaceup() and M.ritual(c) and c:IsReason(REASON_BATTLE|REASON_EFFECT) and not c:IsReason(REASON_REPLACE) end
function s.reptg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return e:GetHandler():IsAbleToRemove() and eg:IsExists(s.repfilter,1,nil,tp) end
 return Duel.SelectEffectYesNo(tp,e:GetHandler(),96)
end
