--Analyze Phlogiston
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
 e2:SetCategory(CATEGORY_TODECK|CATEGORY_DESTROY)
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
 e4:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH)
 e4:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e4:SetCode(EVENT_BE_MATERIAL)
 e4:SetProperty(EFFECT_FLAG_DELAY)
 e4:SetCountLimit(1,{id,1})
 e4:SetCondition(s.matcon)
 e4:SetTarget(s.thtg)
 e4:SetOperation(s.thop)
 c:RegisterEffect(e4)
end
s.listed_series={0x1a05}
function s.fire(c) return c:IsMonster() and c:IsAttribute(ATTRIBUTE_FIRE) and c:IsRace(R) end
function s.spfilter(c) return s.fire(c) and c:IsAbleToGraveAsCost() end
function s.racegroup(g) return g:CheckDifferentPropertyBinary(function(c) return c:GetRace()&R end) end
function s.rescon(g,e,tp,mg) return s.racegroup(g) and Duel.GetMZoneCount(tp,g)>0 end
function s.spcon(e,c)
 if c==nil then return true end
 local tp=c:GetControler()
 local g=Duel.GetMatchingGroup(s.spfilter,tp,LOCATION_HAND|LOCATION_MZONE,0,e:GetHandler())
 return aux.SelectUnselectGroup(g,e,tp,1,3,s.rescon,0)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,c)
 local g=Duel.GetMatchingGroup(s.spfilter,tp,LOCATION_HAND|LOCATION_MZONE,0,e:GetHandler())
 local sg=aux.SelectUnselectGroup(g,e,tp,1,3,s.rescon,1,tp,HINTMSG_TOGRAVE,nil,nil,true)
 if #sg>0 then sg:KeepAlive();e:SetLabelObject(sg);return true end
 return false
end
function s.spop(e,tp,eg,ep,ev,re,r,rp,c)
 local g=e:GetLabelObject()
 if g then Duel.SendtoGrave(g,REASON_COST);g:DeleteGroup() end
end
function s.dis(c) return c:IsMonster() and c:IsAttribute(ATTRIBUTE_FIRE) and c:IsDiscardable() end
function s.deckfilter(c) return s.fire(c) and c:IsAbleToDeck() end
function s.discheck(c,tp,e)
 local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.deckfilter),tp,LOCATION_GRAVE,0,nil)
 -- A discarded monster becomes a possible recycle material if it can actually reach the GY.
 if s.deckfilter(c) and c:IsAbleToGraveAsCost() then g:AddCard(c) end
 return aux.SelectUnselectGroup(g,e,tp,3,3,s.racegroup,0)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(function(c) return s.dis(c) and s.discheck(c,tp,e) end,tp,LOCATION_HAND,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISCARD)
 local g=Duel.SelectMatchingCard(tp,function(c) return s.dis(c) and s.discheck(c,tp,e) end,tp,LOCATION_HAND,0,1,1,nil)
 Duel.SendtoGrave(g,REASON_COST|REASON_DISCARD)
end
function s.desfilter(c) return c:IsFaceup() and c:HasLevel() and c:IsLevelBelow(8) end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.desfilter,tp,0,LOCATION_MZONE,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,3,tp,LOCATION_GRAVE)
 local g=Duel.GetMatchingGroup(s.desfilter,tp,0,LOCATION_MZONE,nil)
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,#g,1-tp,0)
end
function s.op(e,tp)
 local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.deckfilter),tp,LOCATION_GRAVE,0,nil)
 if not aux.SelectUnselectGroup(g,e,tp,3,3,s.racegroup,0) then return end
 local sg=aux.SelectUnselectGroup(g,e,tp,3,3,s.racegroup,1,tp,HINTMSG_TODECK)
 if #sg==3 and Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)==3 then
  Duel.BreakEffect()
  Duel.Destroy(Duel.GetMatchingGroup(s.desfilter,tp,0,LOCATION_MZONE,nil),REASON_EFFECT)
 end
end
function s.matcon(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler();local rc=c:GetReasonCard()
 return (r&REASON_FUSION)~=0 and rc and rc:IsAttribute(ATTRIBUTE_FIRE)
end
function s.thfilter(c) return s.fire(c) and c:IsLevelBelow(5) and c:IsAbleToHand() end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.thfilter),tp,LOCATION_DECK|LOCATION_GRAVE,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK|LOCATION_GRAVE)
end
function s.thop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.thfilter),tp,LOCATION_DECK|LOCATION_GRAVE,0,1,1,nil)
 if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,g) end
end
