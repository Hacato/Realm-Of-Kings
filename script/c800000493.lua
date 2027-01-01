--Finalize Phoenix
--Original creator supplied card; TCG implementation: Maren Vale
local s,id=GetID()
local R=RACE_PYRO|RACE_AQUA|RACE_THUNDER
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_FIELD)
 e:SetCode(EFFECT_SPSUMMON_PROC)
 e:SetProperty(EFFECT_FLAG_UNCOPYABLE)
 e:SetRange(LOCATION_HAND)
 e:SetCondition(s.spcon)
 e:SetTarget(s.sptg)
 e:SetOperation(s.spop)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,0))
 e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e2:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e2:SetCode(EVENT_SUMMON_SUCCESS)
 e2:SetProperty(EFFECT_FLAG_DELAY)
 e2:SetCountLimit(1,id)
 e2:SetCost(s.cost)
 e2:SetTarget(s.tg)
 e2:SetOperation(s.op)
 c:RegisterEffect(e2)
 local e3=e2:Clone()
 e3:SetCode(EVENT_SPSUMMON_SUCCESS)
 c:RegisterEffect(e3)
 local e4=Effect.CreateEffect(c)
 e4:SetDescription(aux.Stringid(id,1))
 e4:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e4:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e4:SetCode(EVENT_BE_MATERIAL)
 e4:SetProperty(EFFECT_FLAG_DELAY)
 e4:SetCountLimit(1,{id,1})
 e4:SetCondition(s.matcon)
 e4:SetTarget(s.mattg)
 e4:SetOperation(s.matop)
 c:RegisterEffect(e4)
end
s.listed_series={0x1a05}
function s.fire(c) return c:IsMonster() and c:IsAttribute(ATTRIBUTE_FIRE) and c:IsRace(R) end
function s.spfilter(c) return s.fire(c) and c:IsAbleToGraveAsCost() end
function s.rescon(g,e,tp,mg) return g:CheckDifferentPropertyBinary(function(c) return c:GetRace()&R end) and Duel.GetMZoneCount(tp,g)>0 end
function s.spcon(e,c)
 if c==nil then return true end
 local tp=c:GetControler()
 local g=Duel.GetMatchingGroup(s.spfilter,tp,LOCATION_MZONE,0,nil)
 return aux.SelectUnselectGroup(g,e,tp,2,2,s.rescon,0)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,c)
 local g=Duel.GetMatchingGroup(s.spfilter,tp,LOCATION_MZONE,0,nil)
 local sg=aux.SelectUnselectGroup(g,e,tp,2,2,s.rescon,1,tp,HINTMSG_TOGRAVE,nil,nil,true)
 if #sg>0 then sg:KeepAlive();e:SetLabelObject(sg);return true end
 return false
end
function s.spop(e,tp,eg,ep,ev,re,r,rp,c)
 local g=e:GetLabelObject()
 if g then Duel.SendtoGrave(g,REASON_COST);g:DeleteGroup() end
end
function s.deckfilter(c) return s.fire(c) and c:IsAbleToDeckAsCost() end
function s.revive(c,e,tp) return s.fire(c) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
function s.costcheck(g,e,tp,mg)
 return Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.revive),tp,LOCATION_GRAVE,0,1,g,e,tp)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=Duel.GetMatchingGroup(s.deckfilter,tp,LOCATION_GRAVE,0,nil)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and aux.SelectUnselectGroup(g,e,tp,1,2,s.costcheck,0) end
 local sg=aux.SelectUnselectGroup(g,e,tp,1,2,s.costcheck,1,tp,HINTMSG_TODECK)
 e:SetLabel(Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_COST))
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
function s.op(e,tp)
 local ft=math.min(Duel.GetLocationCount(tp,LOCATION_MZONE),e:GetLabel())
 if Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT) then ft=math.min(ft,1) end
 if ft<=0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.revive),tp,LOCATION_GRAVE,0,1,ft,nil,e,tp)
 if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
end
function s.matcon(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler();local rc=c:GetReasonCard()
 return (r&REASON_FUSION)~=0 and rc and rc:IsAttribute(ATTRIBUTE_FIRE)
end
function s.matfilter(c,e,tp)
 return c:IsAttribute(ATTRIBUTE_FIRE) and c:IsRace(RACE_PYRO) and (not c:IsLocation(LOCATION_REMOVED) or c:IsFaceup()) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.mattg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.matfilter),tp,LOCATION_HAND|LOCATION_GRAVE|LOCATION_REMOVED,0,1,nil,e,tp) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND|LOCATION_GRAVE|LOCATION_REMOVED)
end
function s.matop(e,tp)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.matfilter),tp,LOCATION_HAND|LOCATION_GRAVE|LOCATION_REMOVED,0,1,1,nil,e,tp)
 if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
end
