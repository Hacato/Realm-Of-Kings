--Chemicalize Pet Woof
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
 e2:SetCategory(CATEGORY_DRAW)
 e2:SetType(EFFECT_TYPE_IGNITION)
 e2:SetRange(LOCATION_MZONE)
 e2:SetCountLimit(1,{id,1})
 e2:SetCondition(function(e,tp) return Duel.GetFieldGroupCount(tp,LOCATION_GRAVE,0)<=10 end)
 e2:SetCost(s.cost)
 e2:SetTarget(s.tg)
 e2:SetOperation(s.op)
 c:RegisterEffect(e2)
 -- Supported Quick Effect promotion from Chemicalize Structure Force/Volshield.
 local qe=e2:Clone()
 qe:SetType(EFFECT_TYPE_QUICK_O)
 qe:SetCode(EVENT_FREE_CHAIN)
 qe:SetHintTiming(0,TIMINGS_CHECK_MONSTER|TIMING_MAIN_END)
 qe:SetCondition(s.quickcon)
 c:RegisterEffect(qe)
end
s.listed_series={CHEM,ASSIST}
function s.releasefilter(c,tp)
 return c:IsSetCard(ASSIST) and c:IsRace(RACE_AQUA) and (c:IsLocation(LOCATION_HAND) or c:IsLocation(LOCATION_MZONE)) and Duel.GetMZoneCount(tp,c)>0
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
function s.costfilter(c) return c:IsMonster() and c:IsAttribute(ATTRIBUTE_FIRE) and c:IsRace(RACES) and c:IsAbleToGraveAsCost() end
function s.groupcheck(sg,e,tp,mg)
 return Duel.IsPlayerCanDraw(tp,#sg) and sg:CheckDifferentPropertyBinary(function(c) return c:GetRace()&RACES end)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=Duel.GetMatchingGroup(s.costfilter,tp,LOCATION_HAND,0,nil)
 if chk==0 then return #g>0 and aux.SelectUnselectGroup(g,e,tp,1,2,s.groupcheck,0) end
 local sg=aux.SelectUnselectGroup(g,e,tp,1,2,s.groupcheck,1,tp,HINTMSG_TOGRAVE)
 e:SetLabel(Duel.SendtoGrave(sg,REASON_COST))
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,e:GetLabel())
end
function s.op(e,tp) if e:GetLabel()>0 then Duel.Draw(tp,e:GetLabel(),REASON_EFFECT) end end

function s.quickcon(e,tp)
 local c=e:GetHandler()
 if not Duel.IsMainPhase() or not c:IsSetCard(CHEM) then return false end
 local g=c:GetEquipGroup()
 return g:IsExists(function(ec) return ec:IsFaceup() and not ec:IsDisabled() and ec:GetEquipTarget()==c and (ec:IsCode(800000504) or (ec:IsCode(800000501) and c:IsLevel(10))) end,1,nil) and Duel.GetFieldGroupCount(tp,LOCATION_GRAVE,0)<=10
end
