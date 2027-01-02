--Volcalize Compound
--Original creator supplied card; TCG implementation: Maren Vale
local s,id=GetID()
local CHEM=0x1a05
local R=RACE_PYRO|RACE_AQUA|RACE_THUNDER
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCategory(CATEGORY_TODECK+CATEGORY_DRAW)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetCountLimit(1,id)
 e:SetCondition(s.con)
 e:SetCost(s.cost1)
 e:SetTarget(s.tg)
 e:SetOperation(s.op1)
 c:RegisterEffect(e)
 local e2=e:Clone()
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetCountLimit(1,{id,1})
 e2:SetCost(s.cost2)
 e2:SetOperation(s.op2)
 c:RegisterEffect(e2)
end
s.listed_series={CHEM}
function s.con(e,tp) return Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsAttribute,ATTRIBUTE_FIRE),tp,LOCATION_MZONE,0,1,nil) end
function s.filter1(c,tp)
 return c:IsMonster() and c:IsAttribute(ATTRIBUTE_FIRE) and c:IsRace(R) and (not c:IsLocation(LOCATION_REMOVED) or c:IsFaceup()) and c:IsAbleToDeckAsCost() and Duel.IsPlayerCanDraw(tp,c:IsLevel(10) and 2 or 1)
end
function s.cost1(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.filter1,tp,LOCATION_GRAVE|LOCATION_REMOVED,0,1,nil,tp) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local tc=Duel.SelectMatchingCard(tp,s.filter1,tp,LOCATION_GRAVE|LOCATION_REMOVED,0,1,1,nil,tp):GetFirst()
 local n=tc:IsLevel(10) and 2 or 1
 Duel.SendtoDeck(tc,nil,SEQ_DECKSHUFFLE,REASON_COST)
 e:SetLabel(n)
end
function s.filter2(c) return c:IsSetCard(CHEM) and c:IsAbleToDeckAsCost() end
function s.groupcheck(g,e,tp,mg) return Duel.IsPlayerCanDraw(tp,#g) end
function s.cost2(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=Duel.GetMatchingGroup(s.filter2,tp,LOCATION_HAND|LOCATION_ONFIELD,0,e:GetHandler())
 if chk==0 then return #g>0 and aux.SelectUnselectGroup(g,e,tp,1,#g,s.groupcheck,0) end
 local sg=aux.SelectUnselectGroup(g,e,tp,1,#g,s.groupcheck,1,tp,HINTMSG_TODECK)
 e:SetLabel(Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_COST))
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,e:GetLabel())
end
function s.op1(e,tp)
 if Duel.Draw(tp,1,REASON_EFFECT)>0 and e:GetLabel()==2 then Duel.BreakEffect();Duel.Draw(tp,1,REASON_EFFECT) end
end
function s.op2(e,tp)
 if e:GetLabel()>0 then Duel.Draw(tp,e:GetLabel(),REASON_EFFECT) end
 local e1=Effect.CreateEffect(e:GetHandler())
 e1:SetDescription(aux.Stringid(id,2))
 e1:SetType(EFFECT_TYPE_FIELD)
 e1:SetCode(EFFECT_CANNOT_ACTIVATE)
 e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_CLIENT_HINT)
 e1:SetTargetRange(1,0)
 e1:SetValue(function(e,re,tp) return re:GetHandler():IsLocation(LOCATION_HAND) and not re:GetHandler():IsSetCard(CHEM) end)
 e1:SetReset(RESET_PHASE|PHASE_END)
 Duel.RegisterEffect(e1,tp)
end
