-- Infinite Track Wyrm Draco (center)
Duel.LoadScript("rook_maximum5.lua")
local s,id=GetID()
local M=ROKMaximum5
s.MaximumAttack=3500
s.listed_series={0x1568}
s.listed_names={800000555,800000556,800000558,800000559}
function s.initial_effect(c)
 M.common(c,false)
 M.install(c,aux.Stringid(id,0))
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,4))
 e:SetType(EFFECT_TYPE_FIELD)
 e:SetCode(EFFECT_SPSUMMON_PROC)
 e:SetProperty(EFFECT_FLAG_UNCOPYABLE)
 e:SetRange(LOCATION_HAND)
 e:SetCountLimit(1,id)
 e:SetCondition(s.spcon)
 e:SetTarget(s.sptg)
 e:SetOperation(s.spop)
 c:RegisterEffect(e)
 -- Core effect: optional destroy up to two opposing cards after actual Maximum Summon.
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetCategory(CATEGORY_DESTROY)
 e2:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e2:SetProperty(EFFECT_FLAG_DELAY)
 e2:SetCode(EVENT_SPSUMMON_SUCCESS)
 e2:SetCondition(s.descon)
 e2:SetTarget(s.destg)
 e2:SetOperation(s.desop)
 c:RegisterEffect(e2)
 -- [L]: uncapped 300 x hand, via center as the battling monster.
 local e3=Effect.CreateEffect(c)
 e3:SetType(EFFECT_TYPE_SINGLE)
 e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e3:SetRange(LOCATION_MZONE)
 e3:SetCode(EFFECT_UPDATE_ATTACK)
 e3:SetCondition(M.corecon)
 e3:SetValue(function(e) return Duel.GetFieldGroupCount(e:GetHandlerPlayer(),LOCATION_HAND,0)*300 end)
 c:RegisterEffect(e3)
 -- [LL]: once per turn battle protection while controlling a Field Spell.
 local e4=Effect.CreateEffect(c)
 e4:SetType(EFFECT_TYPE_SINGLE)
 e4:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e4:SetRange(LOCATION_MZONE)
 e4:SetCode(EFFECT_INDESTRUCTABLE_COUNT)
 e4:SetCondition(function(e) return M.corecon(e) and M.field(e:GetHandlerPlayer()) end)
 e4:SetCountLimit(1)
 e4:SetValue(function(e,re,r,rp) return (r&REASON_BATTLE)~=0 end)
 c:RegisterEffect(e4)
 -- [R]: recycle one Wyrm and destroy targeted S/T.
 local e5=Effect.CreateEffect(c)
 e5:SetDescription(aux.Stringid(id,2))
 e5:SetCategory(CATEGORY_DESTROY|CATEGORY_DRAW)
 e5:SetType(EFFECT_TYPE_IGNITION)
 e5:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e5:SetRange(LOCATION_MZONE)
 e5:SetCountLimit(1)
 e5:SetCondition(M.corecon)
 e5:SetCost(s.cost)
 e5:SetTarget(s.tg)
 e5:SetOperation(s.op)
 c:RegisterEffect(e5)
 -- [RR]: negate opponent monster effect targeting any of the five pieces or own Field Spell.
 local e6=Effect.CreateEffect(c)
 e6:SetDescription(aux.Stringid(id,3))
 e6:SetCategory(CATEGORY_NEGATE)
 e6:SetType(EFFECT_TYPE_QUICK_O)
 e6:SetCode(EVENT_CHAINING)
 e6:SetRange(LOCATION_MZONE)
 e6:SetCountLimit(1)
 e6:SetCondition(s.negcon)
 e6:SetCost(s.negcost)
 e6:SetTarget(s.negtg)
 e6:SetOperation(s.negop)
 c:RegisterEffect(e6)
end
function s.rel(c,tp) return c:IsMonster() and c:IsSetCard(0x1568) and c:IsControler(tp) and c:IsLocation(LOCATION_MZONE) end
function s.spcon(e,c)
 if not c then return true end
 local tp=c:GetControler()
 return M.field(tp) and Duel.CheckReleaseGroupCost(tp,s.rel,1,1,false,aux.ReleaseCheckMMZ,c,tp)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,c)
 local g=Duel.SelectReleaseGroupCost(tp,s.rel,1,1,false,aux.ReleaseCheckMMZ,e:GetHandler(),tp)
 if #g==0 then return false end
 g:KeepAlive() e:SetLabelObject(g) return true
end
function s.spop(e,tp) local g=e:GetLabelObject() Duel.Release(g,REASON_COST) g:DeleteGroup() end
function s.descon(e) local c=e:GetHandler() return M.corecon(e) and c:IsSummonType(SUMMON_TYPE_MAXIMUM) end
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDestructable,tp,0,LOCATION_ONFIELD,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,1-tp,LOCATION_ONFIELD)
end
function s.desop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 local g=Duel.SelectMatchingCard(tp,Card.IsDestructable,tp,0,LOCATION_ONFIELD,1,2,nil)
 if #g>0 then Duel.Destroy(g,REASON_EFFECT) end
end
function s.cf(c) return c:IsRace(RACE_WYRM) and c:IsAbleToDeckAsCost() and not c:IsType(TYPE_EXTRA) end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.cf,tp,LOCATION_GRAVE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local g=Duel.SelectMatchingCard(tp,s.cf,tp,LOCATION_GRAVE,0,1,1,nil)
 Duel.SendtoDeck(g,nil,SEQ_DECKBOTTOM,REASON_COST)
end
function s.tf(c) return c:IsSpellTrap() and c:IsDestructable() end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsOnField() and s.tf(chkc) end
 if chk==0 then return Duel.IsExistingTarget(s.tf,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) and Duel.IsPlayerCanDraw(tp,1) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 local g=Duel.SelectTarget(tp,s.tf,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
 Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
function s.op(e,tp)
 local tc=Duel.GetFirstTarget()
 if not tc or not tc:IsRelateToEffect(e) then return end
 local double=tc:IsType(TYPE_FIELD) and tc:IsControler(tp)
 if Duel.Destroy(tc,REASON_EFFECT)>0 then
  if Duel.Draw(tp,1,REASON_EFFECT)>0 and double then Duel.Draw(tp,1,REASON_EFFECT) end
 end
end
function s.targetcheck(c,tp,unit)
 return (unit and M.links[c]==unit and c:IsLocation(LOCATION_MZONE)) or (c:IsLocation(LOCATION_FZONE) and c:IsControler(tp))
end
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
 if not M.corecon(e) or rp==tp or not re:IsActiveType(TYPE_MONSTER) or not Duel.IsChainDisablable(ev) then return false end
 local g=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
 return g and g:IsExists(s.targetcheck,1,nil,tp,M.unit(e:GetHandler()))
end
function s.nc(c) return c:IsSetCard(0x1568) and c:IsDiscardable() end
function s.negcost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.nc,tp,LOCATION_HAND,0,1,nil) end
 Duel.DiscardHand(tp,s.nc,1,1,REASON_COST|REASON_DISCARD)
end
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
end
function s.negop(e,tp,eg,ep,ev) Duel.NegateEffect(ev) end
