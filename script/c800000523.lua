--Demolition Meltdown Dragon Darkness Blasthamut
--Rush-to-TCG implementation: Maren Vale
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcMix(c,true,true,800000533,800000544)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetCategory(CATEGORY_DECKDES|CATEGORY_DESTROY|CATEGORY_DAMAGE)
 e1:SetType(EFFECT_TYPE_IGNITION)
 e1:SetRange(LOCATION_MZONE)
 e1:SetCountLimit(1,id)
 e1:SetTarget(s.tg)
 e1:SetOperation(s.op)
 c:RegisterEffect(e1)
end
s.listed_names={800000533,800000544}
function s.filter(c) return c:IsFacedown() end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDiscardDeck(1-tp,3) end
 Duel.SetOperationInfo(0,CATEGORY_DECKDES,nil,0,1-tp,3)
 Duel.SetPossibleOperationInfo(0,CATEGORY_DESTROY,nil,1,1-tp,LOCATION_ONFIELD)
 Duel.SetPossibleOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,500)
end
function s.op(e,tp)
 if Duel.DiscardDeck(1-tp,3,REASON_EFFECT)~=3 then return end
 local g=Duel.GetOperatedGroup()
 local ct=g:FilterCount(function(c) return c:IsLocation(LOCATION_GRAVE) and c:IsMonster() end,nil)
 if ct==0 then return end
 local dg=Duel.GetMatchingGroup(s.filter,tp,0,LOCATION_ONFIELD,nil)
 if #dg==0 or not Duel.SelectYesNo(tp,aux.Stringid(id,1)) then return end
 Duel.BreakEffect()
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 local sg=dg:Select(tp,1,math.min(ct,#dg),nil)
 local n=Duel.Destroy(sg,REASON_EFFECT)
 if n>0 then Duel.Damage(1-tp,n*500,REASON_EFFECT) end
end
