--Visas Anagata
--Original Japanese source; fan card implementation by Maren Vale
local s,id=GetID()
local VISAS=0x199
local HEART=0x207
local STARFROST=56099748
function s.initial_effect(c)
 c:EnableReviveLimit()
 Synchro.AddProcedure(c,nil,1,1,s.ntfilter,1,99)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_CHANGE_CODE)
 e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e1:SetRange(LOCATION_ONFIELD|LOCATION_GRAVE)
 e1:SetValue(STARFROST)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,0))
 e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e2:SetType(EFFECT_TYPE_IGNITION)
 e2:SetRange(LOCATION_MZONE)
 e2:SetCountLimit(1,{id,0})
 e2:SetCost(s.cost)
 e2:SetTarget(s.sptg)
 e2:SetOperation(s.spop)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetDescription(aux.Stringid(id,1))
 e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
 e3:SetCode(EVENT_DESTROYED)
 e3:SetProperty(EFFECT_FLAG_DELAY)
 e3:SetCountLimit(1,{id,1})
 e3:SetCondition(s.destcon)
 e3:SetTarget(s.desttg)
 e3:SetOperation(s.destop)
 c:RegisterEffect(e3)
end
s.listed_series={VISAS,HEART}
s.listed_names={STARFROST}
function s.ntfilter(c,sc,sumtype,tp)
 return c:IsNotTuner(sc,tp) or c:IsSetCard(VISAS,sc,sumtype,tp)
end
function s.costfilter(c,tp)
 return c:IsMonster() and c:IsSetCard(VISAS) and c:IsAbleToRemoveAsCost()
  and (not c:IsLocation(LOCATION_ONFIELD) or c:IsFaceup())
  and Duel.GetMZoneCount(tp,c)>0
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local loc=LOCATION_HAND|LOCATION_ONFIELD|LOCATION_GRAVE
 if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,loc,0,1,nil,tp) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
 local g=Duel.SelectMatchingCard(tp,s.costfilter,tp,loc,0,1,1,nil,tp)
 Duel.Remove(g,POS_FACEUP,REASON_COST)
end
function s.spfilter(c,e,tp)
 return c:IsMonster() and c:IsAttack(1500) and c:IsDefense(2100) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
function s.spop(e,tp)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
 if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
end
function s.destcon(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 return c:IsReason(REASON_BATTLE) or (c:IsReason(REASON_EFFECT) and rp==1-tp)
end
function s.heartfilter(c,e,tp)
 return c:IsSetCard(HEART) and c:IsAttack(3000) and c:IsCanBeSpecialSummoned(e,0,tp,true,false)
  and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end
function s.desttg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.heartfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.destop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectMatchingCard(tp,s.heartfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp)
 if #g>0 then Duel.SpecialSummon(g,0,tp,tp,true,false,POS_FACEUP) end
 --Do not CompleteProcedure: an ignored summon condition is not a proper Fusion/Synchro/Xyz/Link Summon.
end
