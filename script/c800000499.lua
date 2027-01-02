--Chemicalize Pet Purr
--Original creator supplied card; TCG implementation: Maren Vale
local s,id=GetID()
local CHEM=0x1a05
local ASSIST=0x1a06
local RACES=RACE_PYRO|RACE_AQUA|RACE_THUNDER
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_FIELD)
 e:SetProperty(EFFECT_FLAG_UNCOPYABLE)
 e:SetCode(EFFECT_SPSUMMON_PROC)
 e:SetRange(LOCATION_HAND)
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 e:SetCondition(s.spcon)
 e:SetTarget(s.sptg)
 e:SetOperation(s.spop)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,0))
 e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
 e2:SetCode(EVENT_SUMMON_SUCCESS)
 e2:SetProperty(EFFECT_FLAG_DELAY)
 e2:SetCountLimit(1,{id,1})
 e2:SetTarget(s.handtg)
 e2:SetOperation(s.handop)
 c:RegisterEffect(e2)
 local e3=e2:Clone()
 e3:SetCode(EVENT_SPSUMMON_SUCCESS)
 c:RegisterEffect(e3)
 local e4=Effect.CreateEffect(c)
 e4:SetDescription(aux.Stringid(id,1))
 e4:SetCategory(CATEGORY_RECOVER)
 e4:SetType(EFFECT_TYPE_IGNITION)
 e4:SetRange(LOCATION_MZONE)
 e4:SetCountLimit(1,{id,2})
 e4:SetCondition(s.gycon)
 e4:SetCost(s.cost)
 e4:SetTarget(s.tg)
 e4:SetOperation(function(e,tp) Duel.Recover(tp,800,REASON_EFFECT) end)
 c:RegisterEffect(e4)
 -- Supported Quick Effect promotion from Chemicalize Structure Force/Volshield.
 local qe=e4:Clone()
 qe:SetType(EFFECT_TYPE_QUICK_O)
 qe:SetCode(EVENT_FREE_CHAIN)
 qe:SetHintTiming(0,TIMINGS_CHECK_MONSTER|TIMING_MAIN_END)
 qe:SetCondition(s.quickcon)
 c:RegisterEffect(qe)
end
s.listed_series={CHEM,ASSIST}
function s.releasefilter(c,tp)
 return c:IsSetCard(ASSIST) and c:IsRace(RACE_THUNDER) and (c:IsLocation(LOCATION_HAND) or c:IsLocation(LOCATION_MZONE)) and Duel.GetMZoneCount(tp,c)>0
end
function s.spcon(e,c)
 if c==nil then return true end
 local tp=c:GetControler()
 return Duel.GetReleaseGroup(tp,true):IsExists(s.releasefilter,1,c,tp)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,c)
 local g=Duel.GetReleaseGroup(tp,true):Filter(s.releasefilter,e:GetHandler(),tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
 local sg=g:Select(tp,1,1,nil)
 if #sg==0 then return false end
 sg:KeepAlive();e:SetLabelObject(sg);return true
end
function s.spop(e,tp,eg,ep,ev,re,r,rp,c)
 local g=e:GetLabelObject()
 if g then Duel.Release(g,REASON_COST);g:DeleteGroup() end
end
function s.handfilter(c,e,tp) return c:IsSetCard(CHEM) and c:IsLevelBelow(4) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
function s.handtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.handfilter,tp,LOCATION_HAND,0,1,nil,e,tp) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
end
function s.handop(e,tp)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectMatchingCard(tp,s.handfilter,tp,LOCATION_HAND,0,1,1,nil,e,tp)
 if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
end
function s.gycon(e,tp) return Duel.IsExistingMatchingCard(Card.IsRace,tp,LOCATION_GRAVE,0,1,nil,RACES) end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,2) end
 Duel.DiscardDeck(tp,2,REASON_COST)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,800)
end

function s.quickcon(e,tp)
 local c=e:GetHandler()
 if not Duel.IsMainPhase() or not c:IsSetCard(CHEM) then return false end
 local g=c:GetEquipGroup()
 return g:IsExists(function(ec) return ec:IsFaceup() and not ec:IsDisabled() and ec:GetEquipTarget()==c and (ec:IsCode(800000504) or (ec:IsCode(800000501) and c:IsLevel(10))) end,1,nil) and s.gycon(e,tp)
end
