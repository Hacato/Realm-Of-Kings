--Demolition Art - Total Destruction
--Rush Duel source 160208058, TCG adaptation
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCategory(CATEGORY_TODECK+CATEGORY_DESTROY)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_ATTACK_ANNOUNCE)
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 e:SetCondition(function(e,tp) local a=Duel.GetAttacker() return a and a:IsControler(1-tp) end)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
function s.filter(c) return c:IsMonster() and c:IsRace(RACE_WYRM) and c:IsAbleToDeck() end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_GRAVE,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_GRAVE)
 Duel.SetPossibleOperationInfo(0,CATEGORY_DESTROY,nil,1,1-tp,LOCATION_MZONE)
end
function s.op(e,tp)
 local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.filter),tp,LOCATION_GRAVE,0,nil)
 if #g==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local sg=g:Select(tp,1,math.min(6,#g),nil)
 local levels={}
 for tc in sg:Iter() do levels[tc]=tc:GetLevel() end
 Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
 local n=0
 for tc in sg:Iter() do if tc:IsLocation(LOCATION_DECK|LOCATION_EXTRA) then n=n+(levels[tc] or 0) end end
 local dg=Duel.GetMatchingGroup(Card.IsPosition,tp,0,LOCATION_MZONE,nil,POS_FACEUP_ATTACK)
 if n>=16 and #dg>0 and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then Duel.BreakEffect();Duel.Destroy(dg,REASON_EFFECT) end
end
