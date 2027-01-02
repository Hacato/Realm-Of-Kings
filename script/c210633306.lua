--Puella Magi Madoka Kaname
Duel.LoadScript("puella-second.lua")
local s,id=GetID()
local P=PuellaSecond
s.counter_place_list={COUNTER_SPELL}
s.listed_names={id}
s.listed_series={0xf72,0xf73}
function s.initial_effect(c)
 P.Base(c,id,1,0,500)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION) e:SetRange(LOCATION_PZONE)
 e:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH)
 e:SetCost(s.searchcost) e:SetTarget(s.searchtg) e:SetOperation(s.searchop)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_IGNITION) e2:SetRange(LOCATION_MZONE)
 e2:SetCountLimit(1) e2:SetCategory(CATEGORY_DESTROY)
 e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e2:SetCost(P.OneCounter) e2:SetTarget(s.destg) e2:SetOperation(s.desop)
 c:RegisterEffect(e2)
 Duel.AddCustomActivityCounter(id,ACTIVITY_SPSUMMON,s.allowed)
end
function s.allowed(c) return c:IsSetCard(P.PM) or c:IsSetCard(P.MADOKA) end
function s.searchcost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetCustomActivityCount(id,tp,ACTIVITY_SPSUMMON)==0 and P.OneCounter(e,tp,eg,ep,ev,re,r,rp,0) end
 P.OneCounter(e,tp,eg,ep,ev,re,r,rp,1)
 local x=Effect.CreateEffect(e:GetHandler())
 x:SetType(EFFECT_TYPE_FIELD) x:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
 x:SetProperty(EFFECT_FLAG_PLAYER_TARGET|EFFECT_FLAG_OATH)
 x:SetTargetRange(1,0)
 x:SetTarget(function(e,c) return not s.allowed(c) end)
 x:SetReset(RESET_PHASE|PHASE_END) Duel.RegisterEffect(x,tp)
end
function s.same(c,code)
 return c:IsFaceup() and c:IsSetCard(P.PM) and c:IsCode(code)
end
function s.searchfilter(c,tp)
 return c:IsMonster() and c:IsType(TYPE_PENDULUM) and c:IsSetCard(P.PM) and c:IsAbleToHand()
  and not Duel.IsExistingMatchingCard(s.same,tp,LOCATION_ONFIELD|LOCATION_EXTRA,0,1,nil,c:GetCode())
end
function s.searchtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.searchfilter,tp,LOCATION_DECK,0,1,nil,tp) end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.searchop(e,tp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectMatchingCard(tp,s.searchfilter,tp,LOCATION_DECK,0,1,1,nil,tp)
 if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT) Duel.ConfirmCards(1-tp,g) end
end
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(1-tp) and chkc:IsOnField() end
 if chk==0 then return Duel.IsExistingTarget(aux.TRUE,tp,0,LOCATION_ONFIELD,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 local g=Duel.SelectTarget(tp,aux.TRUE,tp,0,LOCATION_ONFIELD,1,1,nil)
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
function s.desop(e)
 local tc=Duel.GetFirstTarget()
 if tc and tc:IsRelateToEffect(e) then Duel.Destroy(tc,REASON_EFFECT) end
end
